import Foundation
import Observation

/// Protocolo de control de la sesión de entrenamiento y temporizadores (guia-diseño.md §4 Pantallas 7 y 8).
@MainActor
protocol WorkoutSessionServiceProtocol: AnyObject {
    var state: WorkoutSessionState? { get set }
    var isSessionActive: Bool { get }
    var isResting: Bool { get }
    var formattedElapsed: String { get }
    var formattedRestRemaining: String { get }
    var recentSessionRecord: WorkoutSessionRecord? { get }
    var lastWriteWasPending: Bool { get }
    
    // Interrupción y recuperación de sesión
    var hasInterruptedSession: Bool { get }
    var interruptedWorkoutTitle: String? { get }
    func restoreInterruptedSession() -> DailyWorkout?
    func discardInterruptedSession()
    
    func startSession(workout: DailyWorkout)
    func updateSet(exerciseIndex: Int, setIndex: Int, actualKilos: Double?, actualReps: Int?)
    func completeCurrentSet(actualKilos: Double, actualReps: Int)
    func adjustRest(by seconds: Int)
    func skipRest()
    func refreshTimers()
    func finishAndSaveSession(perceivedEffort: PerceivedEffort?) async throws -> WorkoutSessionRecord
    func applySessionProgression(effort: PerceivedEffort, record: WorkoutSessionRecord, workout: DailyWorkout?) async throws
    func discardSession()
    func endSession()
}

/// Implementación Mock con temporizadores reales para el Hito 0 y pruebas.
@MainActor
@Observable
final class MockWorkoutSessionService: WorkoutSessionServiceProtocol {
    var state: WorkoutSessionState?
    var recentSessionRecord: WorkoutSessionRecord?
    var lastWriteWasPending: Bool = false
    private var sessionTimer: Timer?
    private var restTimer: Timer?
    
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
            print("Aviso al restaurar sesión previa: \(error.localizedDescription)")
            #endif
            return nil
        }
    }
    
    init() {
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
    
    private func persistActiveSession() {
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
            print("Error al codificar estado de sesión: \(error.localizedDescription)")
            #endif
        }
    }
    
    private func clearPersistedSession() {
        UserDefaults.standard.removeObject(forKey: "pesocoach_interrupted_workout_session")
        self.hasInterruptedSession = false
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
        
        self.state = WorkoutSessionState(
            workout: workout,
            currentExerciseIndex: initialExIndex,
            currentSetIndex: initialSetIndex,
            elapsedSeconds: 0,
            isResting: false,
            restRemainingSeconds: 90,
            restTotalSeconds: 90,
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
        
        // Marcar la serie actual como completada
        if currentState.currentExerciseIndex < currentState.workout.exercises.count {
            var exercise = currentState.workout.exercises[currentState.currentExerciseIndex]
            if currentState.currentSetIndex < exercise.sets.count {
                exercise.sets[currentState.currentSetIndex].isCompleted = true
                exercise.sets[currentState.currentSetIndex].actualKilos = actualKilos
                exercise.sets[currentState.currentSetIndex].actualReps = actualReps
                currentState.workout.exercises[currentState.currentExerciseIndex] = exercise
            }
        }
        
        // Iniciar descanso (Pantalla 8) con la duración real del ejercicio/serie
        let restSec = currentState.currentSet?.restSeconds ?? 90
        let targetEndDate = Date().addingTimeInterval(Double(restSec))
        currentState.isResting = true
        currentState.restRemainingSeconds = restSec
        currentState.restTotalSeconds = restSec
        currentState.restEndDate = targetEndDate
        self.state = currentState
        persistActiveSession()
        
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
            persistActiveSession()
        }
    }
    
    func skipRest() {
        guard var currentState = state, currentState.isResting else { return }
        restTimer?.invalidate()
        restTimer = nil
        
        // Avanzar a la siguiente serie o siguiente ejercicio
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
            let record = WorkoutSessionRecord.mockSummary
            self.recentSessionRecord = record
            endSession()
            return record
        }
        
        var completedSets = 0
        var totalSets = 0
        var completedExercises = 0
        var summaries: [ExercisePerformanceSummary] = []
        
        for exercise in currentState.workout.exercises {
            let exerciseCompletedSets = exercise.sets.filter(\.isCompleted).count
            completedSets += exerciseCompletedSets
            totalSets += exercise.sets.count
            
            let isFullyCompleted = exerciseCompletedSets == exercise.sets.count && !exercise.sets.isEmpty
            if isFullyCompleted {
                completedExercises += 1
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
                    text = "Completado"
                    isPositive = true
                }
                summaries.append(ExercisePerformanceSummary(exerciseName: exercise.name, progressionText: text, isPositive: isPositive))
            } else if exerciseCompletedSets > 0 {
                summaries.append(ExercisePerformanceSummary(exerciseName: exercise.name, progressionText: "Incompleto (\(exerciseCompletedSets)/\(exercise.sets.count) series)", isPositive: false))
            } else {
                summaries.append(ExercisePerformanceSummary(exerciseName: exercise.name, progressionText: "Saltado (0/\(exercise.sets.count))", isPositive: false))
            }
        }
        
        let allCompleted = completedExercises == currentState.workout.exercises.count && completedSets == totalSets
        let feedback: String
        if allCompleted {
            feedback = "Excelente trabajo. La próxima semana subimos la carga progresiva en \(currentState.workout.exercises.first?.name ?? "tus ejercicios clave")."
        } else {
            feedback = "Sesión parcial registrada (\(completedSets) de \(totalSets) series hechas). Mantendremos la carga la próxima semana para consolidar la técnica."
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
        self.recentSessionRecord = record
        endSession()
        return record
    }
    
    func applySessionProgression(effort: PerceivedEffort, record: WorkoutSessionRecord, workout: DailyWorkout?) async throws {
        var updatedRecord = record
        updatedRecord.perceivedEffort = effort
        self.recentSessionRecord = updatedRecord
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
                    self.persistActiveSession()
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
