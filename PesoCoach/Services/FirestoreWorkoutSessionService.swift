import Foundation
import Observation
import FirebaseAuth
import FirebaseFirestore

/// Implementación real de WorkoutSessionServiceProtocol respaldada por Cloud Firestore (Hito 3).
/// Gestiona la ejecución interactiva del entrenamiento, temporizadores y persistencia
/// del registro histórico en `users/{uid}/sessions/{sessionId}`.
@MainActor
@Observable
final class FirestoreWorkoutSessionService: WorkoutSessionServiceProtocol {
    var state: WorkoutSessionState?
    var recentSessionRecord: WorkoutSessionRecord?
    
    private var sessionTimer: Timer?
    private var restTimer: Timer?
    private let db = Firestore.firestore()
    
    var isSessionActive: Bool {
        state != nil
    }
    
    var isResting: Bool {
        state?.isResting ?? false
    }
    
    var formattedElapsed: String {
        let seconds = state?.elapsedSeconds ?? 0
        let mins = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
    
    var formattedRestRemaining: String {
        let seconds = state?.restRemainingSeconds ?? 0
        let mins = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
    
    func startSession(workout: DailyWorkout) {
        var initialExIndex = 0
        var initialSetIndex = 0
        for (eIndex, ex) in workout.exercises.enumerated() {
            if let sIndex = ex.sets.firstIndex(where: { !$0.isCompleted }) {
                initialExIndex = eIndex
                initialSetIndex = sIndex
                break
            }
        }
        
        self.state = WorkoutSessionState(
            workout: workout,
            currentExerciseIndex: initialExIndex,
            currentSetIndex: initialSetIndex,
            elapsedSeconds: 0,
            isResting: false,
            restRemainingSeconds: 90,
            restTotalSeconds: 90
        )
        
        startElapsedTimer()
    }
    
    func completeCurrentSet(actualKilos: Double, actualReps: Int) {
        guard var currentState = state else { return }
        
        if currentState.currentExerciseIndex < currentState.workout.exercises.count {
            var exercise = currentState.workout.exercises[currentState.currentExerciseIndex]
            if currentState.currentSetIndex < exercise.sets.count {
                exercise.sets[currentState.currentSetIndex].isCompleted = true
                exercise.sets[currentState.currentSetIndex].actualKilos = actualKilos
                exercise.sets[currentState.currentSetIndex].actualReps = actualReps
                currentState.workout.exercises[currentState.currentExerciseIndex] = exercise
            }
        }
        
        currentState.isResting = true
        currentState.restRemainingSeconds = 90
        currentState.restTotalSeconds = 90
        self.state = currentState
        
        startRestCountdown()
    }
    
    func adjustRest(by seconds: Int) {
        guard var currentState = state, currentState.isResting else { return }
        let newRemaining = max(0, currentState.restRemainingSeconds + seconds)
        currentState.restRemainingSeconds = newRemaining
        currentState.restTotalSeconds = max(newRemaining, currentState.restTotalSeconds)
        self.state = currentState
    }
    
    func skipRest() {
        guard var currentState = state, currentState.isResting else { return }
        restTimer?.invalidate()
        restTimer = nil
        
        if let exercise = currentState.currentExercise {
            if currentState.currentSetIndex + 1 < exercise.sets.count {
                currentState.currentSetIndex += 1
            } else if currentState.currentExerciseIndex + 1 < currentState.workout.exercises.count {
                currentState.currentExerciseIndex += 1
                currentState.currentSetIndex = 0
            }
        }
        
        currentState.isResting = false
        self.state = currentState
    }
    
    func finishAndSaveSession(perceivedEffort: PerceivedEffort?) async throws -> WorkoutSessionRecord {
        guard let currentState = state else {
            throw NSError(
                domain: "PesoCoach.WorkoutSession",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "No hay ninguna sesión activa para finalizar."]
            )
        }
        
        // 1. Calcular estadísticas y resúmenes de rendimiento
        var completedSets = 0
        var totalSets = 0
        var completedExercises = 0
        var summaries: [ExercisePerformanceSummary] = []
        
        for exercise in currentState.workout.exercises {
            let exerciseCompletedSets = exercise.sets.filter(\.isCompleted).count
            completedSets += exerciseCompletedSets
            totalSets += exercise.sets.count
            
            if exerciseCompletedSets > 0 {
                completedExercises += 1
                
                // Comparar última serie con la meta inicial
                let lastCompleted = exercise.sets.filter(\.isCompleted).last
                let targetKilos = exercise.sets.first?.targetKilos ?? 0
                let actualKilos = lastCompleted?.actualKilos ?? targetKilos
                let diff = actualKilos - targetKilos
                
                let text: String
                let isPositive: Bool
                if diff > 0 {
                    text = "+\(String(format: "%.0f", diff)) kg"
                    isPositive = true
                } else if diff < 0 {
                    text = "\(String(format: "%.0f", diff)) kg"
                    isPositive = false
                } else {
                    text = "Igual"
                    isPositive = false
                }
                
                summaries.append(
                    ExercisePerformanceSummary(
                        exerciseName: exercise.name,
                        progressionText: text,
                        isPositive: isPositive
                    )
                )
            }
        }
        
        if summaries.isEmpty {
            summaries = [
                ExercisePerformanceSummary(exerciseName: currentState.workout.title, progressionText: "Hecho", isPositive: true)
            ]
        }
        
        let feedback = "Buen control hoy. La próxima semana subimos medio paso en \(currentState.workout.exercises.first?.name ?? "sentadilla")."
        
        let record = WorkoutSessionRecord(
            id: UUID().uuidString,
            workoutId: currentState.workout.id,
            workoutTitle: currentState.workout.title,
            date: Date(),
            durationSeconds: max(60, currentState.elapsedSeconds),
            completedSetsCount: completedSets,
            totalSetsCount: totalSets,
            completedExercisesCount: completedExercises,
            totalExercisesCount: currentState.workout.exercises.count,
            exerciseSummaries: summaries,
            coachFeedback: feedback,
            perceivedEffort: perceivedEffort
        )
        
        // 2. Persistir en Firestore si el usuario está autenticado
        if let uid = Auth.auth().currentUser?.uid {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(record)
            if let dict = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                try await db.collection("users")
                    .document(uid)
                    .collection("sessions")
                    .document(record.id)
                    .setData(dict)
            }
            
            // 3. Actualizar el estado del día en el plan actual de Firestore a "Hecho"
            let planDocRef = db.collection("users").document(uid).collection("plans").document("current")
            let planDoc = try? await planDocRef.getDocument()
            if let planData = planDoc?.data() {
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                if let jsonData = try? JSONSerialization.data(withJSONObject: planData),
                   var plan = try? decoder.decode(WorkoutPlan.self, from: jsonData) {
                    for i in 0..<plan.days.count {
                        if plan.days[i].id == currentState.workout.id {
                            plan.days[i].status = .done
                        }
                    }
                    let planEncoder = JSONEncoder()
                    planEncoder.dateEncodingStrategy = .iso8601
                    if let updatedData = try? planEncoder.encode(plan),
                       let updatedDict = try? JSONSerialization.jsonObject(with: updatedData) as? [String: Any] {
                        try? await planDocRef.setData(updatedDict, merge: true)
                    }
                }
            }
        }
        
        self.recentSessionRecord = record
        endSession()
        return record
    }
    
    func discardSession() {
        endSession()
    }
    
    func endSession() {
        sessionTimer?.invalidate()
        sessionTimer = nil
        restTimer?.invalidate()
        restTimer = nil
        self.state = nil
    }
    
    private func startElapsedTimer() {
        sessionTimer?.invalidate()
        sessionTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self = self, var currentState = self.state else { return }
                currentState.elapsedSeconds += 1
                self.state = currentState
            }
        }
    }
    
    private func startRestCountdown() {
        restTimer?.invalidate()
        restTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self = self, var currentState = self.state, currentState.isResting else { return }
                if currentState.restRemainingSeconds > 0 {
                    currentState.restRemainingSeconds -= 1
                    self.state = currentState
                } else {
                    self.skipRest()
                }
            }
        }
    }
}

