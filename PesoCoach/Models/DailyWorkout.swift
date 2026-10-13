import Foundation

/// Jornada de entrenamiento diaria (guia-diseño.md §3 DayStrip y Hoy).
struct DailyWorkout: Identifiable, Codable, Equatable {
    var id: String
    var dayOfWeekLetter: String  // "L", "M", "X", "J", "V", "S", "D"
    var dayOfWeekName: String    // "Lunes", "Martes", etc.
    var dayNumberInPlan: Int?    // 1 de 4, 2 de 4... (nil si es descanso)
    var title: String            // "Pierna y glúteo"
    var summary: String          // Resumen explicativo del coach
    var targetMinutes: Int       // 35
    var targetCalories: Int      // 320
    var muscleGroups: [String]   // ["Cuádriceps", "Glúteos", "Isquios"]
    var status: DayStatus
    var exercises: [Exercise]
    
    enum DayStatus: String, Codable {
        case done = "Hecho"
        case today = "Hoy"
        case planned = "Plan"
        case rest = "Descanso"
    }
}
