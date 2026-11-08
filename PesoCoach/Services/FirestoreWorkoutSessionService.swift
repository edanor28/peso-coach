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
    var lastWriteWasPending: Bool = false
    
    private var sessionTimer: Timer?
    private var restTimer: Timer?
    private let db = Firestore.firestore()
    private let notifications: NotificationServiceProtocol?
    
    var hasInterruptedSession: Bool = false
    var interruptedWorkoutTitle: String? {
        interruptedSavedState?.workout.title
    }
    
    private var interruptedSavedState: WorkoutSessionState? {
        guard let data = UserDefaults.standard.data(forKey: "pesocoach_interrupted_workout_session") else {
            return nil
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do {
            return try decoder.decode(WorkoutSessionState.self, from: data)
        } catch {
            #if DEBUG
            print("Aviso al decodificar sesión interrumpida: \(error.localizedDescription)")
            #endif
            return nil
        }
    }
    
    init(notifications: NotificationServiceProtocol? = nil) {
        self.notifications = notifications
        checkForInterruptedSession()
    }
    
    func checkForInterruptedSession() {
        if let saved = interruptedSavedState {
            if let timestamp = saved.lastSavedTimestamp, Date().timeIntervalSince(timestamp) > 86400 {
                discardInterruptedSession()
            } else {
                self.hasInterruptedSession = true
            }
        } else {
            self.hasInterruptedSession = false
        }
    }
    
    func restoreInterruptedSession() -> DailyWorkout? {
        guard var saved = interruptedSavedState else { return nil }
        let savedElapsed = saved.elapsedSeconds
        saved.sessionStartDate = Date().addingTimeInterval(-Double(savedElapsed))
        self.state = saved
        self.hasInterruptedSession = false
        startElapsedTimer()
        if saved.isResting {
            if let endDate = saved.restEndDate, endDate <= Date() {
                skipRest()
            } else if saved.restRemainingSeconds <= 0 {
                skipRest()
            } else {
                startRestCountdown()
            }
        }
        return saved.workout
    }
    
    func discardInterruptedSession() {
        clearPersistedSession()
    }
    
    private func removeLegacyActiveSessionField(uid: String) {
        let flagKey = "pesocoach_legacy_activeSession_cleaned_\(uid)"
        guard !UserDefaults.standard.bool(forKey: flagKey) else { return }
        
        Task {
            do {
                try await db.collection("users").document(uid).updateData([
                    "activeSession": FieldValue.delete()
                ])
                UserDefaults.standard.set(true, forKey: flagKey)
            } catch {
                #if DEBUG
                let nsError = error as NSError
                print("Error al limpiar campo obsoleto activeSession de users/\(uid): [\(nsError.domain): \(nsError.code)] \(error.localizedDescription)")
                #endif
            }
        }
    }
    
    private func persistActiveSession(remote: Bool = true) {
        guard var currentState = state else {
            clearPersistedSession()
            return
        }
        currentState.lastSavedTimestamp = Date()
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        do {
            let data = try encoder.encode(currentState)
            UserDefaults.standard.set(data, forKey: "pesocoach_interrupted_workout_session")
        } catch {
            #if DEBUG
            let nsError = error as NSError
            print("Error al codificar estado de sesión: [\(nsError.domain): \(nsError.code)] \(error.localizedDescription)")
            #endif
        }
        
        guard remote else { return }
        
        if let uid = Auth.auth().currentUser?.uid {
            removeLegacyActiveSessionField(uid: uid)
            
            let stateDict: [String: Any] = [
                "workoutId": currentState.workout.id,
                "workoutTitle": currentState.workout.title,
                "currentExerciseIndex": currentState.currentExerciseIndex,
                "currentSetIndex": currentState.currentSetIndex,
                "elapsedSeconds": currentState.elapsedSeconds,
                "isResting": currentState.isResting,
                "lastSaved": FieldValue.serverTimestamp()
            ]
            Task {
                do {
                    try await db.collection("users")
                        .document(uid)
                        .collection("activeSession")
                        .document("current")
                        .setData(stateDict)
                } catch {
                    #if DEBUG
                    let nsError = error as NSError
                    print("Error al guardar activeSession/current en Firestore: [\(nsError.domain): \(nsError.code)] \(error.localizedDescription)")
                    #endif
                }
            }
        }
    }
    
    private func clearPersistedSession() {
        UserDefaults.standard.removeObject(forKey: "pesocoach_interrupted_workout_session")
        self.hasInterruptedSession = false
        
        if let uid = Auth.auth().currentUser?.uid {
            Task {
                do {
                    try await db.collection("users")
                        .document(uid)
                        .collection("activeSession")
                        .document("current")
                        .delete()
                } catch {
                    #if DEBUG
                    let nsError = error as NSError
                    print("Error al borrar activeSession/current en Firestore: [\(nsError.domain): \(nsError.code)] \(error.localizedDescription)")
                    #endif
                }
            }
        }
    }
    
    var isSessionActive: Bool {
        state != nil
    }
    
    var isResting: Bool {
        state?.isResting ?? false
    }
    
    var formattedElapsed: String {
        guard let state = state else { return "00:00" }
        let seconds: Int
        if let startDate = state.sessionStartDate {
            seconds = max(0, Int(Date().timeIntervalSince(startDate)))
        } else {
            seconds = state.elapsedSeconds
        }
        let mins = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
    
    var formattedRestRemaining: String {
        guard let state = state else { return "00:00" }
        let seconds: Int
        if let endDate = state.restEndDate {
            seconds = max(0, Int(ceil(endDate.timeIntervalSinceNow)))
        } else {
            seconds = state.restRemainingSeconds
        }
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
        
        let initialRest = (initialExIndex < workout.exercises.count && initialSetIndex < workout.exercises[initialExIndex].sets.count)
            ? workout.exercises[initialExIndex].sets[initialSetIndex].restSeconds
            : 90
        
        self.state = WorkoutSessionState(
            workout: workout,
            currentExerciseIndex: initialExIndex,
            currentSetIndex: initialSetIndex,
            elapsedSeconds: 0,
            isResting: false,
            restRemainingSeconds: initialRest,
            restTotalSeconds: initialRest,
            sessionStartDate: Date(),
            restEndDate: nil
        )
        persistActiveSession()
        
        startElapsedTimer()
    }
    
    func updateSet(exerciseIndex: Int, setIndex: Int, actualKilos: Double?, actualReps: Int?) {
        guard var currentState = state else { return }
        guard exerciseIndex < currentState.workout.exercises.count else { return }
        var exercise = currentState.workout.exercises[exerciseIndex]
        guard setIndex < exercise.sets.count else { return }
        
        if let kilos = actualKilos {
            exercise.sets[setIndex].actualKilos = kilos
        }
        if let reps = actualReps {
            exercise.sets[setIndex].actualReps = reps
        }
        currentState.workout.exercises[exerciseIndex] = exercise
        self.state = currentState
        persistActiveSession()
    }
    
    func completeCurrentSet(actualKilos: Double, actualReps: Int) {
        guard var currentState = state else { return }
        
        var targetRest = 90
        if currentState.currentExerciseIndex < currentState.workout.exercises.count {
            var exercise = currentState.workout.exercises[currentState.currentExerciseIndex]
            if currentState.currentSetIndex < exercise.sets.count {
                exercise.sets[currentState.currentSetIndex].isCompleted = true
                exercise.sets[currentState.currentSetIndex].actualKilos = actualKilos
                exercise.sets[currentState.currentSetIndex].actualReps = actualReps
                targetRest = exercise.sets[currentState.currentSetIndex].restSeconds
                currentState.workout.exercises[currentState.currentExerciseIndex] = exercise
            }
        }
        
        let targetEndDate = Date().addingTimeInterval(Double(targetRest))
        currentState.isResting = true
        currentState.restRemainingSeconds = targetRest
        currentState.restTotalSeconds = targetRest
        currentState.restEndDate = targetEndDate
        self.state = currentState
        persistActiveSession()
        
        let nextExercise = currentState.currentExerciseIndex < currentState.workout.exercises.count ? currentState.workout.exercises[currentState.currentExerciseIndex] : nil
        notifications?.scheduleRestTimerNotification(seconds: targetRest, nextExerciseName: nextExercise?.name)
        
        startRestCountdown()
    }
    
    func adjustRest(by seconds: Int) {
        guard var currentState = state, currentState.isResting else { return }
        let currentRemaining: Int
        if let endDate = currentState.restEndDate {
            currentRemaining = max(0, Int(ceil(endDate.timeIntervalSinceNow)))
        } else {
            currentRemaining = currentState.restRemainingSeconds
        }
        
        let newRemaining = currentRemaining + seconds
        if newRemaining <= 0 {
            skipRest()
        } else {
            currentState.restRemainingSeconds = newRemaining
            currentState.restTotalSeconds = max(newRemaining, currentState.restTotalSeconds)
            currentState.restEndDate = Date().addingTimeInterval(Double(newRemaining))
            self.state = currentState
            let nextExercise = currentState.currentExerciseIndex < currentState.workout.exercises.count ? currentState.workout.exercises[currentState.currentExerciseIndex] : nil
            notifications?.scheduleRestTimerNotification(seconds: newRemaining, nextExerciseName: nextExercise?.name)
            persistActiveSession()
        }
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
        currentState.restEndDate = nil
        currentState.restRemainingSeconds = 0
        self.state = currentState
        notifications?.cancelRestTimerNotification()
        persistActiveSession()
    }
    
    func refreshTimers() {
        guard var currentState = state else { return }
        let now = Date()
        if let startDate = currentState.sessionStartDate {
            currentState.elapsedSeconds = max(0, Int(now.timeIntervalSince(startDate)))
        }
        if currentState.isResting {
            if let endDate = currentState.restEndDate {
                let remaining = Int(ceil(endDate.timeIntervalSince(now)))
                if remaining > 0 {
                    currentState.restRemainingSeconds = remaining
                    self.state = currentState
                } else {
                    currentState.restRemainingSeconds = 0
                    self.state = currentState
                    skipRest()
                    return
                }
            }
        }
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
        
        // 1. Calcular estadísticas y resúmenes de rendimiento (BUG-16)
        var completedSets = 0
        var totalSets = 0
        var completedExercises = 0
        var summaries: [ExercisePerformanceSummary] = []
        
        for exercise in currentState.workout.exercises {
            let exerciseCompletedSets = exercise.sets.filter(\.isCompleted).count
            let exerciseTotalSets = max(1, exercise.sets.count)
            completedSets += exerciseCompletedSets
            totalSets += exercise.sets.count
            
            if exerciseCompletedSets == exerciseTotalSets {
                completedExercises += 1
                
                let targetKilos = exercise.sets.first?.targetKilos ?? 0
                let actualKilos = exercise.sets.last?.actualKilos ?? targetKilos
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
                    text = "Completado"
                    isPositive = true
                }
                
                summaries.append(
                    ExercisePerformanceSummary(
                        exerciseName: exercise.name,
                        progressionText: text,
                        isPositive: isPositive
                    )
                )
            } else if exerciseCompletedSets > 0 {
                summaries.append(
                    ExercisePerformanceSummary(
                        exerciseName: exercise.name,
                        progressionText: "Incompleto (\(exerciseCompletedSets)/\(exerciseTotalSets) series)",
                        isPositive: false
                    )
                )
            } else {
                summaries.append(
                    ExercisePerformanceSummary(
                        exerciseName: exercise.name,
                        progressionText: "Saltado (0/\(exerciseTotalSets))",
                        isPositive: false
                    )
                )
            }
        }
        
        let feedback: String
        let totalExercises = currentState.workout.exercises.count
        if completedSets == 0 {
            feedback = "Sesión finalizada sin series completadas. Descansa y vuelve con fuerza para la próxima."
        } else if completedExercises < totalExercises {
            feedback = "Completaste \(completedSets) de \(totalSets) series. Ajustaremos el volumen en la próxima sesión para que puedas completarla al 100%."
        } else {
            feedback = "Excelente sesión. Has completado todas las series con buen control técnico. Mantén este ritmo."
        }
        
        let calculatedDuration: Int
        if let startDate = currentState.sessionStartDate {
            calculatedDuration = max(60, Int(Date().timeIntervalSince(startDate)))
        } else {
            calculatedDuration = max(60, currentState.elapsedSeconds)
        }
        let record = WorkoutSessionRecord(
            id: UUID().uuidString,
            workoutId: currentState.workout.id,
            workoutTitle: currentState.workout.title,
            date: Date(),
            durationSeconds: calculatedDuration,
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
            let dict = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            
            let outcome = try await FirestoreWrite.commit(timeoutSeconds: 4) { [db] in
                if let dict = dict {
                    try await db.collection("users")
                        .document(uid)
                        .collection("sessions")
                        .document(record.id)
                        .setData(dict)
                }
                
                // 3. Incrementar el contador de sesiones completadas del usuario (BUG-17)
                do {
                    try await db.collection("users").document(uid).setData([
                        "completedSessionsCount": FieldValue.increment(Int64(1))
                    ], merge: true)
                } catch {
                    #if DEBUG
                    print("Aviso al incrementar completedSessionsCount: \(error.localizedDescription)")
                    #endif
                }
                
                // 4. Actualizar el estado del día y de sus ejercicios en el plan dinámico de Firestore
                var targetPlanId: String? = nil
                do {
                    let userDoc = try await db.collection("users").document(uid).getDocument()
                    if let currentPlanId = userDoc.data()?["currentPlanId"] as? String, !currentPlanId.isEmpty {
                        targetPlanId = currentPlanId
                    }
                } catch {
                    #if DEBUG
                    print("Aviso al leer currentPlanId: \(error.localizedDescription)")
                    #endif
                }
                
                // Fallback si no está registrado currentPlanId en el perfil
                if targetPlanId == nil {
                    do {
                        let plansSnapshot = try await db.collection("users").document(uid).collection("plans").limit(to: 1).getDocuments()
                        targetPlanId = plansSnapshot.documents.first?.documentID
                    } catch {
                        #if DEBUG
                        print("Aviso al buscar plan alternativo: \(error.localizedDescription)")
                        #endif
                    }
                }
                
                if let planId = targetPlanId {
                    let planDocRef = db.collection("users").document(uid).collection("plans").document(planId)
                    do {
                        let planDoc = try await planDocRef.getDocument()
                        if let planData = planDoc.data() {
                            let decoder = JSONDecoder()
                            decoder.dateDecodingStrategy = .iso8601
                            let sanitizedPlanData = planData.sanitizingFirestoreTypes()
                            let jsonData = try JSONSerialization.data(withJSONObject: sanitizedPlanData)
                            var plan = try decoder.decode(WorkoutPlan.self, from: jsonData)
                            for i in 0..<plan.days.count {
                                if plan.days[i].id == currentState.workout.id {
                                    if completedExercises == totalExercises && totalExercises > 0 {
                                        plan.days[i].status = .done
                                    }
                                    // Marcar ejercicios completados
                                    for eIndex in 0..<plan.days[i].exercises.count {
                                        let exId = plan.days[i].exercises[eIndex].id
                                        let currentExercise = currentState.workout.exercises.first { $0.id == exId }
                                            ?? currentState.workout.exercises.first { $0.name == plan.days[i].exercises[eIndex].name }
                                        if let ex = currentExercise, !ex.sets.isEmpty, ex.sets.filter(\.isCompleted).count == ex.sets.count {
                                            plan.days[i].exercises[eIndex].isCompleted = true
                                        }
                                    }
                                }
                            }
                            let planEncoder = JSONEncoder()
                            planEncoder.dateEncodingStrategy = .iso8601
                            let updatedData = try planEncoder.encode(plan)
                            if let updatedDict = try JSONSerialization.jsonObject(with: updatedData) as? [String: Any] {
                                try await planDocRef.setData(updatedDict, merge: true)
                            }
                        }
                    } catch {
                        #if DEBUG
                        print("Aviso al actualizar plan en Firestore: \(error.localizedDescription)")
                        #endif
                    }
                }
            }
            
            self.lastWriteWasPending = (outcome == .pendingSync)
        }
        
        self.recentSessionRecord = record
        endSession()
        return record
    }
    
    /// Aplica las sobrecargas progresivas calculadas al plan del usuario y actualiza el esfuerzo en Firestore (Propuesta Subagente 3).
    func applySessionProgression(effort: PerceivedEffort, record: WorkoutSessionRecord, workout: DailyWorkout?) async throws {
        var updatedRecord = record
        updatedRecord.perceivedEffort = effort
        self.recentSessionRecord = updatedRecord
        
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        let outcome = try await FirestoreWrite.commit(timeoutSeconds: 4) { [db] in
            // 1. Guardar el esfuerzo percibido en la sesión en Firestore
            do {
                try await db.collection("users")
                    .document(uid)
                    .collection("sessions")
                    .document(record.id)
                    .setData(["perceivedEffort": effort.rawValue], merge: true)
            } catch {
                #if DEBUG
                print("Error al guardar perceivedEffort en Firestore: \(error.localizedDescription)")
                #endif
            }
            
            // 2. Localizar el plan activo del usuario
            var targetPlanId: String? = nil
            do {
                let userDoc = try await db.collection("users").document(uid).getDocument()
                if let currentPlanId = userDoc.data()?["currentPlanId"] as? String, !currentPlanId.isEmpty {
                    targetPlanId = currentPlanId
                }
            } catch {
                #if DEBUG
                print("Aviso al leer currentPlanId: \(error.localizedDescription)")
                #endif
            }
            
            if targetPlanId == nil {
                do {
                    let plansSnapshot = try await db.collection("users").document(uid).collection("plans").limit(to: 1).getDocuments()
                    targetPlanId = plansSnapshot.documents.first?.documentID
                } catch {
                    #if DEBUG
                    print("Aviso al buscar plan alternativo: \(error.localizedDescription)")
                    #endif
                }
            }
            
            guard let planId = targetPlanId else { return }
            let planDocRef = db.collection("users").document(uid).collection("plans").document(planId)
            
            do {
                let planDoc = try await planDocRef.getDocument()
                guard let planData = planDoc.data() else { return }
                
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                let sanitizedPlanData = planData.sanitizingFirestoreTypes()
                let jsonData = try JSONSerialization.data(withJSONObject: sanitizedPlanData)
                let plan = try decoder.decode(WorkoutPlan.self, from: jsonData)
                
                let targetWorkout = workout
                    ?? plan.days.first { $0.id == record.workoutId }
                    ?? plan.todaysWorkout
                    ?? plan.days.first
                
                guard let resolved = targetWorkout else { return }
                
                let adjustments = AdaptiveProgressionEngine.calculateAdjustments(workout: resolved, effort: effort)
                let progressivePlan = AdaptiveProgressionEngine.applyProgressions(to: plan, workoutId: record.workoutId, adjustments: adjustments)
                
                let planEncoder = JSONEncoder()
                planEncoder.dateEncodingStrategy = .iso8601
                let updatedData = try planEncoder.encode(progressivePlan)
                if let updatedDict = try JSONSerialization.jsonObject(with: updatedData) as? [String: Any] {
                    try await planDocRef.setData(updatedDict, merge: true)
                }
            } catch {
                #if DEBUG
                print("Error al guardar sobrecarga progresiva en Firestore: \(error.localizedDescription)")
                #endif
            }
        }
        
        self.lastWriteWasPending = (outcome == .pendingSync)
    }
    
    func discardSession() {
        endSession()
    }
    
    func endSession() {
        notifications?.cancelRestTimerNotification()
        sessionTimer?.invalidate()
        sessionTimer = nil
        restTimer?.invalidate()
        restTimer = nil
        self.state = nil
        clearPersistedSession()
    }
    
    private func startElapsedTimer() {
        sessionTimer?.invalidate()
        sessionTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self = self, var currentState = self.state else { return }
                if let startDate = currentState.sessionStartDate {
                    currentState.elapsedSeconds = max(0, Int(Date().timeIntervalSince(startDate)))
                } else {
                    currentState.elapsedSeconds += 1
                }
                self.state = currentState
                if currentState.elapsedSeconds % 10 == 0 {
                    self.persistActiveSession(remote: false)
                }
            }
        }
    }
    
    private func startRestCountdown() {
        restTimer?.invalidate()
        restTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self = self, var currentState = self.state, currentState.isResting else { return }
                if let endDate = currentState.restEndDate {
                    let remaining = Int(ceil(endDate.timeIntervalSinceNow))
                    if remaining > 0 {
                        currentState.restRemainingSeconds = remaining
                        self.state = currentState
                    } else {
                        currentState.restRemainingSeconds = 0
                        self.state = currentState
                        self.skipRest()
                    }
                } else if currentState.restRemainingSeconds > 0 {
                    currentState.restRemainingSeconds -= 1
                    self.state = currentState
                } else {
                    self.skipRest()
                }
            }
        }
    }
}
