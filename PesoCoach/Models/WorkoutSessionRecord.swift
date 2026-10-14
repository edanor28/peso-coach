import Foundation

/// Nivel de esfuerzo percibido por el usuario al terminar la sesión (docs/design/13-resumen-sesion.jpg).
enum PerceivedEffort: String, Codable, CaseIterable, Identifiable {
    case easy = "Fácil"
    case justRight = "Justo"
    case hard = "Duro"
    
    var id: String { rawValue }
}

/// Resumen de rendimiento por ejercicio individual (docs/design/13-resumen-sesion.jpg).
struct ExercisePerformanceSummary: Identifiable, Codable, Equatable {
    var id: String { exerciseName }
    var exerciseName: String
    var progressionText: String // "+2 kg", "Igual", "+2 reps", "+5 s"
    var isPositive: Bool        // true si es mejora (resaltado en rojo), false si es neutro
}

/// Registro histórico de sesión completada (guia-diseño.md §4 Pantallas 7 y 13).
/// Persistido en subcolección de Firestore `users/{uid}/sessions/{sessionId}`.
struct WorkoutSessionRecord: Identifiable, Codable, Equatable {
    var id: String
    var workoutId: String
    var workoutTitle: String
    var date: Date
    var durationSeconds: Int
    var completedSetsCount: Int
    var totalSetsCount: Int
    var completedExercisesCount: Int
    var totalExercisesCount: Int
    var exerciseSummaries: [ExercisePerformanceSummary]
    var coachFeedback: String
    var perceivedEffort: PerceivedEffort?
    
    var formattedDurationMinutes: Int {
        max(1, durationSeconds / 60)
    }
}

extension WorkoutSessionRecord {
    /// Mock idéntico a docs/design/13-resumen-sesion.jpg ("Pierna y glúteo · Martes 13").
    static let mockSummary = WorkoutSessionRecord(
        id: "session_mock_13",
        workoutId: "day_lunes",
        workoutTitle: "Pierna y glúteo",
        date: Date(),
        durationSeconds: 34 * 60, // 34 minutos
        completedSetsCount: 12,
        totalSetsCount: 12,
        completedExercisesCount: 4,
        totalExercisesCount: 4,
        exerciseSummaries: [
            ExercisePerformanceSummary(exerciseName: "Sentadilla goblet", progressionText: "+2 kg", isPositive: true),
            ExercisePerformanceSummary(exerciseName: "Zancadas alternas", progressionText: "Igual", isPositive: false),
            ExercisePerformanceSummary(exerciseName: "Peso muerto rumano", progressionText: "+2 reps", isPositive: true),
            ExercisePerformanceSummary(exerciseName: "Plancha abdominal", progressionText: "+5 s", isPositive: true)
        ],
        coachFeedback: "Buen control hoy. La próxima semana subimos medio paso en sentadilla.",
        perceivedEffort: .justRight
    )
}

