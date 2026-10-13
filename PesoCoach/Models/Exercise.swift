import Foundation

/// Ejercicio dentro de una sesión de entrenamiento (guia-diseño.md §3 ExerciseRow).
/// Incluye por ejercicio el consejo estructurado de la IA (CoachTip).
struct Exercise: Identifiable, Codable, Equatable {
    var id: String
    var name: String
    var summary: String
    var targetValueText: String
    var coachTip: String
    var sets: [WorkoutSet]
    var isCompleted: Bool
    
    init(
        id: String = UUID().uuidString,
        name: String,
        summary: String,
        targetValueText: String,
        coachTip: String,
        sets: [WorkoutSet] = [],
        isCompleted: Bool = false
    ) {
        self.id = id
        self.name = name
        self.summary = summary
        self.targetValueText = targetValueText
        self.coachTip = coachTip
        self.sets = sets
        self.isCompleted = isCompleted
    }
}
