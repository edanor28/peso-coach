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
    
    func startSession(workout: DailyWorkout)
    func completeCurrentSet(actualKilos: Double, actualReps: Int)
    func adjustRest(by seconds: Int)
    func skipRest()
    func finishAndSaveSession(perceivedEffort: PerceivedEffort?) async throws -> WorkoutSessionRecord
    func discardSession()
    func endSession()
}

/// Implementación Mock con temporizadores reales para el Hito 0 y pruebas.
@MainActor
@Observable
final class MockWorkoutSessionService: WorkoutSessionServiceProtocol {
    var state: WorkoutSessionState?
    var recentSessionRecord: WorkoutSessionRecord?
    private var sessionTimer: Timer?
    private var restTimer: Timer?
    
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
        
        // Iniciar descanso (Pantalla 8)
        currentState.isResting = true
        currentState.restRemainingSeconds = 42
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
        self.state = currentState
    }
    
    func finishAndSaveSession(perceivedEffort: PerceivedEffort?) async throws -> WorkoutSessionRecord {
        let record = WorkoutSessionRecord.mockSummary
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
