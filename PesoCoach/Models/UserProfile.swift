import Foundation

/// Perfil de usuario según CONVENCIONES.md §1 y guia-diseño.md §4.
/// Codable e Identifiable para Firestore.
struct UserProfile: Identifiable, Codable, Equatable {
    var id: String
    var email: String
    var name: String
    var currentWeight: Double    // ej. 78.4
    var targetWeight: Double     // ej. 73.0
    var heightCm: Int            // ej. 178
    var age: Int                 // ej. 32
    var primaryGoal: FitnessGoal // ej. .fatLoss
    var daysPerWeek: Int         // ej. 4
    var experienceLevel: ExperienceLevel // ej. .intermediate
    var availableEquipment: [String]     // ej. ["Mancuernas", "Barra", "Banco"]
    var completedSessionsCount: Int      // ej. 18
    var memberSince: Date
    
    enum FitnessGoal: String, Codable, CaseIterable {
        case fatLoss = "Perder grasa"
        case buildStrength = "Ganar fuerza"
        case feelBetter = "Sentirme mejor"
        
        var subtitle: String {
            switch self {
            case .fatLoss:
                return "Déficit moderado sin perder masa muscular ni energía."
            case .buildStrength:
                return "Cargas progresivas y ejercicios multiarticulares."
            case .feelBetter:
                return "Consistencia, salud articular y hábitos duraderos."
            }
        }
        
        var iconName: String {
            switch self {
            case .fatLoss:
                return "flame"
            case .buildStrength:
                return "dumbbell"
            case .feelBetter:
                return "heart"
            }
        }
    }
    
    enum ExperienceLevel: String, Codable, CaseIterable {
        case beginner = "Principiante"
        case intermediate = "Intermedio"
        case advanced = "Avanzado"
        
        var subtitle: String {
            switch self {
            case .beginner:
                return "Menos de 1 año entrenando con constancia."
            case .intermediate:
                return "1 a 3 años aprendiendo técnica y progresión."
            case .advanced:
                return "Más de 3 años entrenando de forma regular."
            }
        }
    }
}

extension UserProfile {
    /// Datos mock idénticos a las capturas de Figma (Eduardo, 78,4 kg, meta 73,0 kg)
    static let mockEduardo = UserProfile(
        id: "user_eduardo_mock",
        email: "eduardo@pesocoach.app",
        name: "Eduardo",
        currentWeight: 78.4,
        targetWeight: 73.0,
        heightCm: 178,
        age: 32,
        primaryGoal: .fatLoss,
        daysPerWeek: 4,
        experienceLevel: .intermediate,
        availableEquipment: ["Mancuernas", "Barra", "Banco regulable"],
        completedSessionsCount: 18,
        memberSince: Calendar.current.date(from: DateComponents(year: 2024, month: 9, day: 15)) ?? Date()
    )
}
