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
    var hasCompletedOnboarding: Bool = true
    var trainingEnvironment: TrainingEnvironment = .equipmentHome
    var isSilentMode: Bool = false
    
    enum CodingKeys: String, CodingKey {
        case id, email, name, currentWeight, targetWeight, heightCm, age
        case primaryGoal, daysPerWeek, experienceLevel, availableEquipment
        case completedSessionsCount, memberSince
        case hasCompletedOnboarding
        case trainingEnvironment, isSilentMode
    }
    
    init(
        id: String,
        email: String,
        name: String,
        currentWeight: Double,
        targetWeight: Double,
        heightCm: Int,
        age: Int,
        primaryGoal: FitnessGoal,
        daysPerWeek: Int,
        experienceLevel: ExperienceLevel,
        availableEquipment: [String],
        completedSessionsCount: Int,
        memberSince: Date,
        hasCompletedOnboarding: Bool = true,
        trainingEnvironment: TrainingEnvironment = .equipmentHome,
        isSilentMode: Bool = false
    ) {
        self.id = id
        self.email = email
        self.name = name
        self.currentWeight = currentWeight
        self.targetWeight = targetWeight
        self.heightCm = heightCm
        self.age = age
        self.primaryGoal = primaryGoal
        self.daysPerWeek = daysPerWeek
        self.experienceLevel = experienceLevel
        self.availableEquipment = availableEquipment
        self.completedSessionsCount = completedSessionsCount
        self.memberSince = memberSince
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.trainingEnvironment = trainingEnvironment
        self.isSilentMode = isSilentMode
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        email = try container.decode(String.self, forKey: .email)
        name = try container.decode(String.self, forKey: .name)
        currentWeight = try container.decode(Double.self, forKey: .currentWeight)
        targetWeight = try container.decode(Double.self, forKey: .targetWeight)
        heightCm = try container.decode(Int.self, forKey: .heightCm)
        age = try container.decode(Int.self, forKey: .age)
        primaryGoal = try container.decode(FitnessGoal.self, forKey: .primaryGoal)
        daysPerWeek = try container.decode(Int.self, forKey: .daysPerWeek)
        experienceLevel = try container.decode(ExperienceLevel.self, forKey: .experienceLevel)
        availableEquipment = try container.decode([String].self, forKey: .availableEquipment)
        completedSessionsCount = try container.decode(Int.self, forKey: .completedSessionsCount)
        memberSince = try container.decode(Date.self, forKey: .memberSince)
        hasCompletedOnboarding = try container.decodeIfPresent(Bool.self, forKey: .hasCompletedOnboarding) ?? true
        trainingEnvironment = try container.decodeIfPresent(TrainingEnvironment.self, forKey: .trainingEnvironment) ?? .equipmentHome
        isSilentMode = try container.decodeIfPresent(Bool.self, forKey: .isSilentMode) ?? false
    }
    
    enum TrainingEnvironment: String, Codable, CaseIterable {
        case bodyweightHome = "bodyweightHome"
        case equipmentHome = "equipmentHome"
        case gym = "gym"
        
        var title: String {
            switch self {
            case .bodyweightHome:
                return "Casa (Sin nada)"
            case .equipmentHome:
                return "Casa con equipo"
            case .gym:
                return "Gimnasio"
            }
        }
        
        var subtitle: String {
            switch self {
            case .bodyweightHome:
                return "Entrenamiento de máxima tensión corporal, tempo controlado y sin impacto articular."
            case .equipmentHome:
                return "Mancuernas, bandas o barra con progresión personalizada de cargas."
            case .gym:
                return "Acceso total a máquinas de aislamiento, poleas y barras olímpicas."
            }
        }
        
        var iconName: String {
            switch self {
            case .bodyweightHome:
                return "house.fill"
            case .equipmentHome:
                return "dumbbell.fill"
            case .gym:
                return "figure.strengthtraining.traditional"
            }
        }
    }
    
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
        memberSince: Date(),
        trainingEnvironment: .equipmentHome,
        isSilentMode: false
    )
}
