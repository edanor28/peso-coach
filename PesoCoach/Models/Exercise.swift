import Foundation

enum ExerciseMetricUnit: String, Codable, Equatable {
    case reps
    case repsPerSide
    case seconds
}

enum ExerciseEquipmentType: String, Codable, Equatable {
    case bodyweight
    case dumbbells
    case barbell
    case machine
}

/// Guía técnica estructurada para ejecución segura y ritmo cadencial (Coach de Técnica).
struct ExerciseTechnicalGuide: Codable, Equatable {
    var primaryMuscles: [String]
    var secondaryMuscles: [String]
    var setupInstructions: String
    var executionCue: String
    var commonMistake: String
    var tempoEccentricSeconds: Int
    var tempoIsometricSeconds: Int
    var tempoConcentricSeconds: Int
    
    init(
        primaryMuscles: [String],
        secondaryMuscles: [String] = [],
        setupInstructions: String,
        executionCue: String,
        commonMistake: String,
        tempoEccentricSeconds: Int = 3,
        tempoIsometricSeconds: Int = 1,
        tempoConcentricSeconds: Int = 1
    ) {
        self.primaryMuscles = primaryMuscles
        self.secondaryMuscles = secondaryMuscles
        self.setupInstructions = setupInstructions
        self.executionCue = executionCue
        self.commonMistake = commonMistake
        self.tempoEccentricSeconds = tempoEccentricSeconds
        self.tempoIsometricSeconds = tempoIsometricSeconds
        self.tempoConcentricSeconds = tempoConcentricSeconds
    }
    
    /// Proporciona una guía por defecto analizando el nombre y modalidad del ejercicio.
    static func defaultGuide(for name: String, equipment: ExerciseEquipmentType, unit: ExerciseMetricUnit) -> ExerciseTechnicalGuide {
        let lower = name.lowercased()
        if lower.contains("sentadilla") || lower.contains("squat") {
            return ExerciseTechnicalGuide(
                primaryMuscles: ["Cuádriceps", "Glúteos"],
                secondaryMuscles: ["Isquiotibiales", "Core"],
                setupInstructions: "Pies a la anchura de hombros, puntas ligeramente hacia afuera. Mirada al frente y core firme.",
                executionCue: "Inhala mientras desciendes en 3 segundos abriendo rodillas. Rompe el paralelo y empuja desde los talones.",
                commonMistake: "Despegar los talones del suelo o permitir que las rodillas colapsen hacia adentro.",
                tempoEccentricSeconds: 3,
                tempoIsometricSeconds: 1,
                tempoConcentricSeconds: 1
            )
        } else if lower.contains("zancada") || lower.contains("lunge") {
            return ExerciseTechnicalGuide(
                primaryMuscles: ["Cuádriceps", "Glúteos"],
                secondaryMuscles: ["Gemelos", "Core"],
                setupInstructions: "Pies paralelos a la anchura de caderas. Mancuernas relajadas a los lados y torso erguido.",
                executionCue: "Paso amplio y controlado. Desciende verticalmente hasta que la rodilla trasera casi roce el suelo.",
                commonMistake: "Inclinar el torso en exceso hacia adelante o golpear la rodilla trasera bruscamente contra el suelo.",
                tempoEccentricSeconds: 2,
                tempoIsometricSeconds: 1,
                tempoConcentricSeconds: 1
            )
        } else if lower.contains("peso muerto") || lower.contains("deadlift") {
            return ExerciseTechnicalGuide(
                primaryMuscles: ["Isquiotibiales", "Glúteos"],
                secondaryMuscles: ["Erectores espinales", "Dorsales"],
                setupInstructions: "Pies a la anchura de caderas con rodillas semiflexionadas. Mancuernas pegadas a los muslos.",
                executionCue: "Bisagra de cadera hacia atrás manteniendo la espalda neutra. Siente tensión pura en isquiotibiales y sube empujando cadera.",
                commonMistake: "Redondear la espalda lumbar para bajar más o convertir el movimiento en una sentadilla flexionando rodillas.",
                tempoEccentricSeconds: 3,
                tempoIsometricSeconds: 1,
                tempoConcentricSeconds: 1
            )
        } else if lower.contains("flexion") || lower.contains("push") {
            return ExerciseTechnicalGuide(
                primaryMuscles: ["Pectoral mayor", "Tríceps"],
                secondaryMuscles: ["Deltoides anterior", "Core"],
                setupInstructions: "Manos a la anchura de hombros, dedos extendidos. Cuerpo formando una línea recta desde talones a cabeza.",
                executionCue: "Baja en 3 segundos manteniendo los codos a 45 grados del torso. Toca el pecho y empuja con potencia.",
                commonMistake: "Dejar caer la cadera hacia abajo arqueando la columna lumbar o abrir los codos en 90 grados.",
                tempoEccentricSeconds: 3,
                tempoIsometricSeconds: 1,
                tempoConcentricSeconds: 1
            )
        } else if lower.contains("plancha") || unit == .seconds {
            return ExerciseTechnicalGuide(
                primaryMuscles: ["Recto abdominal", "Transverso"],
                secondaryMuscles: ["Glúteos", "Hombros"],
                setupInstructions: "Apoya los antebrazos bajo los hombros. Piernas estiradas en apoyo metatarsal.",
                executionCue: "Retroversión pélvica: aprieta glúteos fuertemente y empuja el suelo con los codos creando tensión global.",
                commonMistake: "Hundir la pelvis hacia el suelo o levantar los glúteos en triángulo perdiendo la tensión abdominal.",
                tempoEccentricSeconds: 1,
                tempoIsometricSeconds: 1,
                tempoConcentricSeconds: 1
            )
        } else if lower.contains("militar") || lower.contains("hombro") {
            return ExerciseTechnicalGuide(
                primaryMuscles: ["Deltoides anterior y lateral"],
                secondaryMuscles: ["Tríceps", "Serrato"],
                setupInstructions: "Core bloqueado y glúteos firmes. Mancuernas a la altura de las clavículas con codos bajo muñecas.",
                executionCue: "Empuja verticalmente en línea recta sobre la cabeza sin arquear la zona lumbar. Controla la bajada.",
                commonMistake: "Hiperextender la espalda baja al subir las mancuernas por falta de movilidad torácica.",
                tempoEccentricSeconds: 3,
                tempoIsometricSeconds: 1,
                tempoConcentricSeconds: 1
            )
        } else {
            return ExerciseTechnicalGuide(
                primaryMuscles: ["Músculos principales"],
                secondaryMuscles: ["Estabilizadores"],
                setupInstructions: "Adopta una postura estable y neutra con el core activo.",
                executionCue: "Realiza la fase excéntrica en 3 segundos con control total y contracción firme al subir.",
                commonMistake: "Acelerar el movimiento usando inercia y rebotes en vez de tensión muscular continua.",
                tempoEccentricSeconds: 3,
                tempoIsometricSeconds: 1,
                tempoConcentricSeconds: 1
            )
        }
    }
}

/// Ejercicio dentro de una sesión de entrenamiento (guia-diseño.md §3 ExerciseRow).
/// Incluye por ejercicio el consejo estructurado de la IA (CoachTip) y guía técnica opcional.
struct Exercise: Identifiable, Codable, Equatable {
    var id: String
    var name: String
    var summary: String
    var targetValueText: String
    var coachTip: String
    var sets: [WorkoutSet]
    var isCompleted: Bool
    var metricUnit: ExerciseMetricUnit
    var equipmentType: ExerciseEquipmentType
    var technicalGuide: ExerciseTechnicalGuide?
    
    var isBodyweight: Bool {
        equipmentType == .bodyweight
    }
    
    var isTimed: Bool {
        metricUnit == .seconds
    }
    
    var resolvedGuide: ExerciseTechnicalGuide {
        technicalGuide ?? ExerciseTechnicalGuide.defaultGuide(for: name, equipment: equipmentType, unit: metricUnit)
    }
    
    private static func inferMetricUnit(fromSummary summary: String) -> ExerciseMetricUnit {
        do {
            let regex = try NSRegularExpression(pattern: #"\b\d+\s?(s|seg)\b"#, options: [.caseInsensitive])
            let range = NSRange(summary.startIndex..<summary.endIndex, in: summary)
            if regex.firstMatch(in: summary, options: [], range: range) != nil {
                return .seconds
            }
        } catch {
            // Manejo defensivo en caso de error de compilación de expresión regular
        }
        
        let lower = summary.lowercased()
        if lower.contains("por pierna") || lower.contains("por lado") || lower.contains("/lado") || lower.contains("/pierna") {
            return .repsPerSide
        }
        
        return .reps
    }
    
    private static func inferEquipmentType(fromTargetValueText targetValueText: String) -> ExerciseEquipmentType {
        let lower = targetValueText.lowercased()
        if lower.contains("corporal") {
            return .bodyweight
        } else if lower.contains("kg") {
            return .dumbbells
        } else {
            return .bodyweight
        }
    }
    
    init(
        id: String = UUID().uuidString,
        name: String,
        summary: String,
        targetValueText: String,
        coachTip: String,
        sets: [WorkoutSet] = [],
        isCompleted: Bool = false,
        metricUnit: ExerciseMetricUnit? = nil,
        equipmentType: ExerciseEquipmentType? = nil,
        isTimed: Bool? = nil,
        technicalGuide: ExerciseTechnicalGuide? = nil
    ) {
        self.id = id
        self.name = name
        self.summary = summary
        self.targetValueText = targetValueText
        self.coachTip = coachTip
        self.sets = sets
        self.isCompleted = isCompleted
        
        let inferredUnit = Exercise.inferMetricUnit(fromSummary: summary)
        let resolvedUnit: ExerciseMetricUnit
        if let metricUnit = metricUnit {
            resolvedUnit = metricUnit
        } else if isTimed == true {
            resolvedUnit = .seconds
        } else {
            resolvedUnit = inferredUnit
        }
        self.metricUnit = resolvedUnit
        
        self.equipmentType = equipmentType ?? Exercise.inferEquipmentType(fromTargetValueText: targetValueText)
        self.technicalGuide = technicalGuide
    }
    
    init(
        id: String = UUID().uuidString,
        name: String,
        summary: String,
        targetValueText: String,
        coachTip: String,
        sets: [WorkoutSet] = [],
        isCompleted: Bool = false,
        equipmentType: ExerciseEquipmentType?,
        metricUnit: ExerciseMetricUnit? = nil,
        isTimed: Bool? = nil,
        technicalGuide: ExerciseTechnicalGuide? = nil
    ) {
        self.init(
            id: id,
            name: name,
            summary: summary,
            targetValueText: targetValueText,
            coachTip: coachTip,
            sets: sets,
            isCompleted: isCompleted,
            metricUnit: metricUnit,
            equipmentType: equipmentType,
            isTimed: isTimed,
            technicalGuide: technicalGuide
        )
    }
    
    enum CodingKeys: String, CodingKey {
        case id, name, summary, targetValueText, coachTip, sets, isCompleted, metricUnit, equipmentType, technicalGuide
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.name = try container.decode(String.self, forKey: .name)
        self.summary = try container.decode(String.self, forKey: .summary)
        self.targetValueText = try container.decode(String.self, forKey: .targetValueText)
        self.coachTip = try container.decode(String.self, forKey: .coachTip)
        self.sets = try container.decodeIfPresent([WorkoutSet].self, forKey: .sets) ?? []
        self.isCompleted = try container.decodeIfPresent(Bool.self, forKey: .isCompleted) ?? false
        self.technicalGuide = try container.decodeIfPresent(ExerciseTechnicalGuide.self, forKey: .technicalGuide)
        
        if let unit = try container.decodeIfPresent(ExerciseMetricUnit.self, forKey: .metricUnit) {
            self.metricUnit = unit
        } else {
            self.metricUnit = Exercise.inferMetricUnit(fromSummary: summary)
        }
        
        if let eq = try container.decodeIfPresent(ExerciseEquipmentType.self, forKey: .equipmentType) {
            self.equipmentType = eq
        } else {
            self.equipmentType = Exercise.inferEquipmentType(fromTargetValueText: targetValueText)
        }
    }
}
