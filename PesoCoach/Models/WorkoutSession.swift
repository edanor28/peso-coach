import Foundation

/// Estado de la sesión de entrenamiento en curso (guia-diseño.md §4 Pantallas 7 y 8).
struct WorkoutSessionState: Codable, Equatable {
    var workout: DailyWorkout
    var currentExerciseIndex: Int
    var currentSetIndex: Int
    var elapsedSeconds: Int
    var isResting: Bool
    var restRemainingSeconds: Int
    var restTotalSeconds: Int
    var sessionStartDate: Date = Date()
    var restEndDate: Date? = nil
    var lastSavedTimestamp: Date?
    
    var currentExercise: Exercise? {
        guard currentExerciseIndex < workout.exercises.count else { return nil }
        return workout.exercises[currentExerciseIndex]
    }
    
    var currentSet: WorkoutSet? {
        guard let exercise = currentExercise, currentSetIndex < exercise.sets.count else { return nil }
        return exercise.sets[currentSetIndex]
    }
    
    var nextSetPreview: (exerciseName: String, setNumber: Int, totalSets: Int, kilos: Double, reps: Int, isBodyweight: Bool)? {
        guard let exercise = currentExercise else { return nil }
        // Si hay siguiente serie en este ejercicio:
        if currentSetIndex + 1 < exercise.sets.count {
            let nextSet = exercise.sets[currentSetIndex + 1]
            return (exercise.name, nextSet.setNumber, exercise.sets.count, nextSet.targetKilos, nextSet.targetReps, exercise.isBodyweight)
        }
        // Si no, siguiente ejercicio:
        if currentExerciseIndex + 1 < workout.exercises.count {
            let nextEx = workout.exercises[currentExerciseIndex + 1]
            if let firstSet = nextEx.sets.first {
                return (nextEx.name, 1, nextEx.sets.count, firstSet.targetKilos, firstSet.targetReps, nextEx.isBodyweight)
            }
        }
        return nil
    }
}
