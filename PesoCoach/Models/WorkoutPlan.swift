import Foundation

/// Plan semanal generado por la IA (guia-diseño.md §4 Pantalla 3 y 6).
struct WorkoutPlan: Identifiable, Codable, Equatable {
    var id: String
    var title: String
    var weekNumber: Int
    var days: [DailyWorkout]
    var createdAt: Date
    var mesocycleWeek: Int = 1
    var isDeloadWeek: Bool = false
    
    enum CodingKeys: String, CodingKey {
        case id, title, weekNumber, days, createdAt
        case mesocycleWeek, isDeloadWeek
    }
    
    init(
        id: String,
        title: String,
        weekNumber: Int,
        days: [DailyWorkout],
        createdAt: Date,
        mesocycleWeek: Int = 1,
        isDeloadWeek: Bool = false
    ) {
        self.id = id
        self.title = title
        self.weekNumber = weekNumber
        self.days = days
        self.createdAt = createdAt
        self.mesocycleWeek = mesocycleWeek
        self.isDeloadWeek = isDeloadWeek
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.title = try container.decode(String.self, forKey: .title)
        self.weekNumber = try container.decode(Int.self, forKey: .weekNumber)
        self.days = try container.decode([DailyWorkout].self, forKey: .days)
        self.createdAt = try container.decode(Date.self, forKey: .createdAt)
        self.mesocycleWeek = try container.decodeIfPresent(Int.self, forKey: .mesocycleWeek) ?? 1
        self.isDeloadWeek = try container.decodeIfPresent(Bool.self, forKey: .isDeloadWeek) ?? false
    }
    
    var todaysWorkout: DailyWorkout? {
        let todayId = WorkoutPlan.currentDayId()
        return days.first { $0.id == todayId } ?? days.first
    }
    
    /// Comprueba si el plan corresponde a una semana natural anterior y, de ser así, resetea los estados .done a .planned.
    mutating func resetCompletedDaysIfNewWeek() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 2 // Lunes
        let now = Date()
        
        let planWeek = calendar.component(.weekOfYear, from: createdAt)
        let planYear = calendar.component(.yearForWeekOfYear, from: createdAt)
        let currentWeek = calendar.component(.weekOfYear, from: now)
        let currentYear = calendar.component(.yearForWeekOfYear, from: now)
        
        if planYear != currentYear || planWeek != currentWeek {
            let nextWeek = (self.mesocycleWeek % 4) + 1
            let progressed = MesocycleEngine.applyMesocycleProgression(basePlan: self, targetWeek: nextWeek)
            self = progressed
            for i in 0..<days.count {
                if days[i].status == .done {
                    days[i].status = .planned
                }
                for j in 0..<days[i].exercises.count {
                    days[i].exercises[j].isCompleted = false
                    for k in 0..<days[i].exercises[j].sets.count {
                        days[i].exercises[j].sets[k].isCompleted = false
                        days[i].exercises[j].sets[k].actualKilos = nil
                        days[i].exercises[j].sets[k].actualReps = nil
                    }
                }
            }
            self.createdAt = now
            self.weekNumber += 1
        }
    }
    
    /// Devuelve el identificador del día de la semana correspondiente a la fecha actual.
    static func currentDayId() -> String {
        let weekday = Calendar.current.component(.weekday, from: Date())
        switch weekday {
        case 2: return "day_lunes"
        case 3: return "day_martes"
        case 4: return "day_miercoles"
        case 5: return "day_jueves"
        case 6: return "day_viernes"
        case 7: return "day_sabado"
        default: return "day_domingo"
        }
    }
}

extension WorkoutPlan {
    /// Mock base calibrado con los 7 días poblados y todas las series pendientes (isCompleted = false).
    static let mockWeekPlan: WorkoutPlan = {
        let todayId = WorkoutPlan.currentDayId()
        var daysList = [
            DailyWorkout(
                id: "day_lunes",
                dayOfWeekLetter: "L",
                dayOfWeekName: "Lunes",
                dayNumberInPlan: 1,
                title: "Pierna y glúteo",
                summary: "Sentadillas búlgaras, peso muerto rumano y zancadas. Enfoque en control, rango completo y técnica.",
                targetMinutes: 35,
                targetCalories: 320,
                muscleGroups: ["Cuádriceps", "Glúteos", "Isquios"],
                status: todayId == "day_lunes" ? .today : .planned,
                exercises: [
                    Exercise(
                        id: "ex_1",
                        name: "Sentadilla búlgara",
                        summary: "3 series · 10 reps",
                        targetValueText: "16 kg",
                        coachTip: "Pie adelantado firme, torso ligeramente inclinado para enfatizar glúteo.",
                        sets: [
                            WorkoutSet(setNumber: 1, targetKilos: 16, targetReps: 10, actualKilos: 16, actualReps: 10, isCompleted: false),
                            WorkoutSet(setNumber: 2, targetKilos: 16, targetReps: 10, actualKilos: 16, actualReps: 10, isCompleted: false),
                            WorkoutSet(setNumber: 3, targetKilos: 16, targetReps: 10, actualKilos: 16, actualReps: 10, isCompleted: false)
                        ],
                        isCompleted: false,
                        technicalGuide: ExerciseTechnicalGuide(
                            primaryMuscles: ["Glúteo mayor", "Cuádriceps"],
                            secondaryMuscles: ["Isquiotibiales", "Core"],
                            setupInstructions: "Coloca el empeine del pie trasero en el banco o soporte. Da un paso al frente con el pie delantero bien plantado.",
                            executionCue: "Inhala y desciende en 3 segundos inclinando levemente el torso hacia adelante para cargar el glúteo. Empuja con fuerza desde el talón al subir.",
                            commonMistake: "Permitir que la rodilla delantera colapse hacia adentro o curvar la espalda baja.",
                            tempoEccentricSeconds: 3,
                            tempoIsometricSeconds: 1,
                            tempoConcentricSeconds: 1
                        )
                    ),
                    Exercise(
                        id: "ex_2",
                        name: "Zancadas alternas",
                        summary: "3 series · 12 reps",
                        targetValueText: "14 kg",
                        coachTip: "Zancadas controladas. La rodilla delantera no pasa de la punta del pie, torso erguido.",
                        sets: [
                            WorkoutSet(setNumber: 1, targetKilos: 14, targetReps: 12, actualKilos: 14, actualReps: 12, isCompleted: false),
                            WorkoutSet(setNumber: 2, targetKilos: 14, targetReps: 12, actualKilos: 14, actualReps: 12, isCompleted: false),
                            WorkoutSet(setNumber: 3, targetKilos: 14, targetReps: 12, actualKilos: 14, actualReps: 12, isCompleted: false)
                        ],
                        isCompleted: false,
                        technicalGuide: ExerciseTechnicalGuide(
                            primaryMuscles: ["Cuádriceps", "Glúteos"],
                            secondaryMuscles: ["Gemelos", "Core"],
                            setupInstructions: "Pies a la anchura de caderas. Mancuernas relajadas a los costados y mirada hacia el frente.",
                            executionCue: "Da un paso amplio y baja verticalmente hasta que la rodilla trasera casi roce el piso. Empuja el suelo para volver.",
                            commonMistake: "Golpear con fuerza la rodilla trasera contra el suelo o balancear el torso.",
                            tempoEccentricSeconds: 2,
                            tempoIsometricSeconds: 1,
                            tempoConcentricSeconds: 1
                        )
                    ),
                    Exercise(
                        id: "ex_3",
                        name: "Peso muerto rumano",
                        summary: "4 series · 8 reps",
                        targetValueText: "32 kg",
                        coachTip: "Empuja la cadera hacia atrás. Espalda neutra y siente la tensión en los isquiotibiales.",
                        sets: [
                            WorkoutSet(setNumber: 1, targetKilos: 32, targetReps: 8, actualKilos: 32, actualReps: 8, isCompleted: false),
                            WorkoutSet(setNumber: 2, targetKilos: 32, targetReps: 8, actualKilos: 32, actualReps: 8, isCompleted: false),
                            WorkoutSet(setNumber: 3, targetKilos: 32, targetReps: 8, actualKilos: 32, actualReps: 8, isCompleted: false),
                            WorkoutSet(setNumber: 4, targetKilos: 32, targetReps: 8, actualKilos: 32, actualReps: 8, isCompleted: false)
                        ],
                        isCompleted: false,
                        technicalGuide: ExerciseTechnicalGuide(
                            primaryMuscles: ["Isquiotibiales", "Glúteos"],
                            secondaryMuscles: ["Erectores espinales", "Dorsales"],
                            setupInstructions: "Pies a la anchura de caderas, rodillas ligeramente desbloqueadas. Mancuernas rozando los muslos.",
                            executionCue: "Bisagra de cadera pura: lleva los glúteos hacia atrás mientras desciendes las mancuernas por las tibias con espalda plana. Empuja la cadera hacia adelante para subir.",
                            commonMistake: "Flexionar la espalda lumbar para bajar más en vez de empujar la pelvis hacia atrás.",
                            tempoEccentricSeconds: 3,
                            tempoIsometricSeconds: 1,
                            tempoConcentricSeconds: 1
                        )
                    ),
                    Exercise(
                        id: "ex_4",
                        name: "Elevación de talones",
                        summary: "3 series · 15 reps",
                        targetValueText: "Corporal",
                        coachTip: "Pausa de 2 segundos arriba en contracción máxima. Baja despacio.",
                        sets: [
                            WorkoutSet(setNumber: 1, targetKilos: 0, targetReps: 15, actualKilos: 0, actualReps: 15, isCompleted: false),
                            WorkoutSet(setNumber: 2, targetKilos: 0, targetReps: 15, actualKilos: 0, actualReps: 15, isCompleted: false),
                            WorkoutSet(setNumber: 3, targetKilos: 0, targetReps: 15, actualKilos: 0, actualReps: 15, isCompleted: false)
                        ],
                        isCompleted: false,
                        technicalGuide: ExerciseTechnicalGuide(
                            primaryMuscles: ["Gemelos", "Sóleo"],
                            secondaryMuscles: ["Tobillo"],
                            setupInstructions: "Puntas de los pies firmes sobre el suelo o un escalón con apoyo para estabilidad.",
                            executionCue: "Eleva los talones al máximo sintiendo el pico de contracción durante 1 segundo. Baja en 3 segundos sintiendo el estiramiento completo.",
                            commonMistake: "Rebotar en la parte baja sin controlar la fase excéntrica.",
                            tempoEccentricSeconds: 3,
                            tempoIsometricSeconds: 1,
                            tempoConcentricSeconds: 1
                        )
                    )
                ]
            ),
            DailyWorkout(
                id: "day_martes",
                dayOfWeekLetter: "M",
                dayOfWeekName: "Martes",
                dayNumberInPlan: 2,
                title: "Torso y empuje",
                summary: "Press militar con mancuernas, flexiones en déficit y elevaciones laterales.",
                targetMinutes: 40,
                targetCalories: 340,
                muscleGroups: ["Pectoral", "Hombros", "Tríceps"],
                status: todayId == "day_martes" ? .today : .planned,
                exercises: [
                    Exercise(
                        id: "ex_m1",
                        name: "Press militar mancuernas",
                        summary: "4 series · 10 reps",
                        targetValueText: "16 kg",
                        coachTip: "Core apretado, sube vertical sin arquear la zona lumbar.",
                        sets: [
                            WorkoutSet(setNumber: 1, targetKilos: 16, targetReps: 10, actualKilos: 16, actualReps: 10, isCompleted: false),
                            WorkoutSet(setNumber: 2, targetKilos: 16, targetReps: 10, actualKilos: 16, actualReps: 10, isCompleted: false),
                            WorkoutSet(setNumber: 3, targetKilos: 16, targetReps: 10, actualKilos: 16, actualReps: 10, isCompleted: false),
                            WorkoutSet(setNumber: 4, targetKilos: 16, targetReps: 10, actualKilos: 16, actualReps: 10, isCompleted: false)
                        ],
                        isCompleted: false,
                        technicalGuide: ExerciseTechnicalGuide(
                            primaryMuscles: ["Deltoides anterior y lateral"],
                            secondaryMuscles: ["Tríceps", "Serrato"],
                            setupInstructions: "Pies firmes a la anchura de hombros, glúteos y core activados. Mancuernas a la altura de las clavículas.",
                            executionCue: "Empuja verticalmente hasta extender casi por completo los brazos sobre la cabeza. Desciende controlando en 3 segundos.",
                            commonMistake: "Arquear la columna lumbar o balancear el cuerpo para elevar el peso.",
                            tempoEccentricSeconds: 3,
                            tempoIsometricSeconds: 1,
                            tempoConcentricSeconds: 1
                        )
                    ),
                    Exercise(
                        id: "ex_m2",
                        name: "Flexiones controladas",
                        summary: "3 series · 12 reps",
                        targetValueText: "Corporal",
                        coachTip: "Baja en 3 segundos y empuja con fuerza desde el pecho.",
                        sets: [
                            WorkoutSet(setNumber: 1, targetKilos: 0, targetReps: 12, actualKilos: 0, actualReps: 12, isCompleted: false),
                            WorkoutSet(setNumber: 2, targetKilos: 0, targetReps: 12, actualKilos: 0, actualReps: 12, isCompleted: false),
                            WorkoutSet(setNumber: 3, targetKilos: 0, targetReps: 12, actualKilos: 0, actualReps: 12, isCompleted: false)
                        ],
                        isCompleted: false,
                        technicalGuide: ExerciseTechnicalGuide(
                            primaryMuscles: ["Pectoral mayor", "Tríceps"],
                            secondaryMuscles: ["Deltoides anterior", "Core"],
                            setupInstructions: "Manos ligeramente más anchas que los hombros. Cuerpo en bloque rígido de cabeza a talones.",
                            executionCue: "Desciende en 3 segundos manteniendo los codos a 45 grados en forma de punta de flecha. Pausa de 1s abajo y empuja con fuerza.",
                            commonMistake: "Abrir los codos a 90 grados o dejar caer la pelvis arqueando la zona lumbar.",
                            tempoEccentricSeconds: 3,
                            tempoIsometricSeconds: 1,
                            tempoConcentricSeconds: 1
                        )
                    ),
                    Exercise(
                        id: "ex_m3",
                        name: "Elevaciones laterales",
                        summary: "3 series · 15 reps",
                        targetValueText: "8 kg",
                        coachTip: "Lidera con los codos y aguanta medio segundo en la cúspide.",
                        sets: [
                            WorkoutSet(setNumber: 1, targetKilos: 8, targetReps: 15, actualKilos: 8, actualReps: 15, isCompleted: false),
                            WorkoutSet(setNumber: 2, targetKilos: 8, targetReps: 15, actualKilos: 8, actualReps: 15, isCompleted: false),
                            WorkoutSet(setNumber: 3, targetKilos: 8, targetReps: 15, actualKilos: 8, actualReps: 15, isCompleted: false)
                        ],
                        isCompleted: false,
                        technicalGuide: ExerciseTechnicalGuide(
                            primaryMuscles: ["Deltoides lateral"],
                            secondaryMuscles: ["Trapecio superior"],
                            setupInstructions: "Leve inclinación del torso hacia adelante. Mancuernas frente a los muslos con codos suavemente flexionados.",
                            executionCue: "Eleva guiando desde los codos hasta la altura de los hombros. Aguanta 1 segundo arriba y baja despacio en 3 segundos.",
                            commonMistake: "Encoger los hombros llevando la tensión al cuello o impulsarse con las piernas.",
                            tempoEccentricSeconds: 3,
                            tempoIsometricSeconds: 1,
                            tempoConcentricSeconds: 1
                        )
                    )
                ]
            ),
            DailyWorkout(
                id: "day_miercoles",
                dayOfWeekLetter: "X",
                dayOfWeekName: "Miércoles",
                dayNumberInPlan: nil,
                title: "Descanso",
                summary: "Recuperación activa y caminata ligera.",
                targetMinutes: 0,
                targetCalories: 0,
                muscleGroups: [],
                status: .rest,
                exercises: []
            ),
            DailyWorkout(
                id: "day_jueves",
                dayOfWeekLetter: "J",
                dayOfWeekName: "Jueves",
                dayNumberInPlan: 3,
                title: "Tracción y core",
                summary: "Remo con mancuernas, dominadas asistidas y plancha abdominal.",
                targetMinutes: 38,
                targetCalories: 310,
                muscleGroups: ["Espalda", "Bíceps", "Abdomen"],
                status: todayId == "day_jueves" ? .today : .planned,
                exercises: [
                    Exercise(
                        id: "ex_j1",
                        name: "Remo unilateral mancuerna",
                        summary: "4 series · 10 reps",
                        targetValueText: "18 kg",
                        coachTip: "Tira llevando el codo hacia la cadera, sin girar el torso.",
                        sets: [
                            WorkoutSet(setNumber: 1, targetKilos: 18, targetReps: 10, actualKilos: 18, actualReps: 10, isCompleted: false),
                            WorkoutSet(setNumber: 2, targetKilos: 18, targetReps: 10, actualKilos: 18, actualReps: 10, isCompleted: false),
                            WorkoutSet(setNumber: 3, targetKilos: 18, targetReps: 10, actualKilos: 18, actualReps: 10, isCompleted: false),
                            WorkoutSet(setNumber: 4, targetKilos: 18, targetReps: 10, actualKilos: 18, actualReps: 10, isCompleted: false)
                        ],
                        isCompleted: false,
                        technicalGuide: ExerciseTechnicalGuide(
                            primaryMuscles: ["Dorsal ancho", "Trapecio"],
                            secondaryMuscles: ["Bíceps", "Deltoides posterior"],
                            setupInstructions: "Rodilla y mano de apoyo en el banco. Torso paralelo al suelo con columna neutra y recta.",
                            executionCue: "Tira del codo hacia el bolsillo trasero de la cadera apretando la espalda arriba. Desciende estirando el dorsal en 3 segundos.",
                            commonMistake: "Rotar el torso para subir la mancuerna o tirar desde el bíceps en lugar de la espalda.",
                            tempoEccentricSeconds: 3,
                            tempoIsometricSeconds: 1,
                            tempoConcentricSeconds: 1
                        )
                    ),
                    Exercise(
                        id: "ex_j2",
                        name: "Curl de bíceps alterno",
                        summary: "3 series · 12 reps",
                        targetValueText: "10 kg",
                        coachTip: "Codos pegados al cuerpo, supinación completa en la subida.",
                        sets: [
                            WorkoutSet(setNumber: 1, targetKilos: 10, targetReps: 12, actualKilos: 10, actualReps: 12, isCompleted: false),
                            WorkoutSet(setNumber: 2, targetKilos: 10, targetReps: 12, actualKilos: 10, actualReps: 12, isCompleted: false),
                            WorkoutSet(setNumber: 3, targetKilos: 10, targetReps: 12, actualKilos: 10, actualReps: 12, isCompleted: false)
                        ],
                        isCompleted: false,
                        technicalGuide: ExerciseTechnicalGuide(
                            primaryMuscles: ["Bíceps braquial"],
                            secondaryMuscles: ["Braquirradial", "Antebrazo"],
                            setupInstructions: "De pie con mancuernas a los lados y palmas enfrentadas (agarre neutro). Codos pegados a las costillas.",
                            executionCue: "Sube girando la muñeca hacia afuera (supinación) hasta contraer al máximo el bíceps. Baja en 3 segundos sin balanceo.",
                            commonMistake: "Adelantar los codos para ayudarse con el deltoides o balancear la espalda baja.",
                            tempoEccentricSeconds: 3,
                            tempoIsometricSeconds: 1,
                            tempoConcentricSeconds: 1
                        )
                    ),
                    Exercise(
                        id: "ex_j3",
                        name: "Plancha abdominal",
                        summary: "3 series · 45 s",
                        targetValueText: "Corporal",
                        coachTip: "Glúteos y abdomen en tensión constante, línea recta perfecta.",
                        sets: [
                            WorkoutSet(setNumber: 1, targetKilos: 0, targetReps: 45, actualKilos: 0, actualReps: 45, isCompleted: false),
                            WorkoutSet(setNumber: 2, targetKilos: 0, targetReps: 45, actualKilos: 0, actualReps: 45, isCompleted: false),
                            WorkoutSet(setNumber: 3, targetKilos: 0, targetReps: 45, actualKilos: 0, actualReps: 45, isCompleted: false)
                        ],
                        isCompleted: false,
                        metricUnit: .seconds,
                        technicalGuide: ExerciseTechnicalGuide(
                            primaryMuscles: ["Recto abdominal", "Transverso"],
                            secondaryMuscles: ["Glúteos", "Serrato"],
                            setupInstructions: "Apoya los antebrazos bajo los hombros. Pies juntos y mirada hacia las manos.",
                            executionCue: "Activa retroversión de cadera apretando glúteos al 100%. Empuja el suelo alejando los hombros de las orejas.",
                            commonMistake: "Dejar caer la cadera hacia el suelo o arquear la zona lumbar.",
                            tempoEccentricSeconds: 1,
                            tempoIsometricSeconds: 1,
                            tempoConcentricSeconds: 1
                        )
                    )
                ]
            ),
            DailyWorkout(
                id: "day_viernes",
                dayOfWeekLetter: "V",
                dayOfWeekName: "Viernes",
                dayNumberInPlan: 4,
                title: "Cuerpo completo y acondicionamiento",
                summary: "Circuitos metabólicos y ejercicios multiarticulares.",
                targetMinutes: 45,
                targetCalories: 390,
                muscleGroups: ["Cuerpo completo"],
                status: todayId == "day_viernes" ? .today : .planned,
                exercises: [
                    Exercise(
                        id: "ex_v1",
                        name: "Goblet squat",
                        summary: "4 series · 12 reps",
                        targetValueText: "20 kg",
                        coachTip: "Pecho alto, codos por dentro de las rodillas al bajar.",
                        sets: [
                            WorkoutSet(setNumber: 1, targetKilos: 20, targetReps: 12, actualKilos: 20, actualReps: 12, isCompleted: false),
                            WorkoutSet(setNumber: 2, targetKilos: 20, targetReps: 12, actualKilos: 20, actualReps: 12, isCompleted: false),
                            WorkoutSet(setNumber: 3, targetKilos: 20, targetReps: 12, actualKilos: 20, actualReps: 12, isCompleted: false),
                            WorkoutSet(setNumber: 4, targetKilos: 20, targetReps: 12, actualKilos: 20, actualReps: 12, isCompleted: false)
                        ],
                        isCompleted: false
                    ),
                    Exercise(
                        id: "ex_v2",
                        name: "Flexiones con palmada o rodillas",
                        summary: "3 series · 10 reps",
                        targetValueText: "Corporal",
                        coachTip: "Explosividad en la subida, amortigua la bajada.",
                        sets: [
                            WorkoutSet(setNumber: 1, targetKilos: 0, targetReps: 10, actualKilos: 0, actualReps: 10, isCompleted: false),
                            WorkoutSet(setNumber: 2, targetKilos: 0, targetReps: 10, actualKilos: 0, actualReps: 10, isCompleted: false),
                            WorkoutSet(setNumber: 3, targetKilos: 0, targetReps: 10, actualKilos: 0, actualReps: 10, isCompleted: false)
                        ],
                        isCompleted: false
                    ),
                    Exercise(
                        id: "ex_v3",
                        name: "Mountain climbers",
                        summary: "3 series · 30 s",
                        targetValueText: "Corporal",
                        coachTip: "Rodillas hacia el pecho a ritmo constante, cadera baja.",
                        sets: [
                            WorkoutSet(setNumber: 1, targetKilos: 0, targetReps: 30, actualKilos: 0, actualReps: 30, isCompleted: false),
                            WorkoutSet(setNumber: 2, targetKilos: 0, targetReps: 30, actualKilos: 0, actualReps: 30, isCompleted: false),
                            WorkoutSet(setNumber: 3, targetKilos: 0, targetReps: 30, actualKilos: 0, actualReps: 30, isCompleted: false)
                        ],
                        isCompleted: false
                    )
                ]
            ),
            DailyWorkout(
                id: "day_sabado",
                dayOfWeekLetter: "S",
                dayOfWeekName: "Sábado",
                dayNumberInPlan: nil,
                title: "Descanso",
                summary: "Día libre para recuperación neuromuscular.",
                targetMinutes: 0,
                targetCalories: 0,
                muscleGroups: [],
                status: .rest,
                exercises: []
            ),
            DailyWorkout(
                id: "day_domingo",
                dayOfWeekLetter: "D",
                dayOfWeekName: "Domingo",
                dayNumberInPlan: nil,
                title: "Descanso",
                summary: "Preparación de la siguiente semana de entrenamiento.",
                targetMinutes: 0,
                targetCalories: 0,
                muscleGroups: [],
                status: .rest,
                exercises: []
            )
        ]
        
        return WorkoutPlan(
            id: "plan_mock_semana_4",
            title: "Tu semana",
            weekNumber: 4,
            days: daysList,
            createdAt: Date()
        )
    }()
    
    /// Genera una rutina personalizada según los parámetros del perfil de usuario y variante elegida (BUG-13, BUG-14, BUG-19).
    static func generateCustomPlan(for profile: UserProfile, variant: Int = 0) -> WorkoutPlan {
        let onlyBodyweight = profile.availableEquipment.contains("Solo peso corporal") || profile.availableEquipment.isEmpty
        let requestedDays = min(6, max(2, profile.daysPerWeek))
        let todayId = WorkoutPlan.currentDayId()
        let normalizedVariant = abs(variant) % 3
        
        let activeDayIndices: [Int]
        switch requestedDays {
        case 2: activeDayIndices = [0, 3]
        case 3: activeDayIndices = [0, 2, 4]
        case 4: activeDayIndices = [0, 1, 3, 4]
        case 5: activeDayIndices = [0, 1, 2, 3, 4]
        case 6: activeDayIndices = [0, 1, 2, 3, 4, 5]
        default: activeDayIndices = [0, 1, 3, 4]
        }
        
        let variantTitles: [(bw: [String], gym: [String], focus: String)] = [
            (
                bw: [
                    "Piernas y glúteos · Fuerza",
                    "Empuje y core · Control",
                    "Acondicionamiento y estabilidad",
                    "Tracción y core funcional",
                    "Circuito de fuerza base",
                    "Movilidad y resistencia"
                ],
                gym: [
                    "Pierna y glúteo · Fuerza",
                    "Torso y empuje · Fuerza",
                    "Cuerpo completo y fuerza",
                    "Tracción y core · Fuerza",
                    "Cuerpo completo y potencia",
                    "Torso y brazos · Tensión"
                ],
                focus: "Fuerza y Estabilidad"
            ),
            (
                bw: [
                    "Piernas y glúteos · Potencia",
                    "Torso y empuje · Volumen",
                    "Potencia y reactividad",
                    "Tracción y espalda · Densidad",
                    "Circuito alta intensidad",
                    "Estabilidad funcional"
                ],
                gym: [
                    "Pierna y glúteo · Hipertrofia",
                    "Torso y empuje · Volumen",
                    "Cuerpo completo funcional",
                    "Tracción y espalda · Densidad",
                    "Acondicionamiento muscular",
                    "Brazos y hombros · Bombeo"
                ],
                focus: "Hipertrofia Funcional y Potencia"
            ),
            (
                bw: [
                    "Circuito metabólico de piernas",
                    "Empuje metabólico y core",
                    "Cuerpo completo alta cadencia",
                    "Tracción dinámica y resistencia",
                    "Circuito metabólico quemagrasa",
                    "Capacidad de trabajo"
                ],
                gym: [
                    "Piernas y cadena posterior",
                    "Empuje y hombro metabólico",
                    "Complejo metabólico con mancuernas",
                    "Espalda y bíceps densidad",
                    "Cuerpo completo y pulsaciones",
                    "Resistencia neuromuscular"
                ],
                focus: "Resistencia Metabólica y Core"
            )
        ]
        
        let currentVariantData = variantTitles[normalizedVariant]
        
        let baseDays: [(id: String, letter: String, name: String, muscles: [String], mins: Int, cals: Int)] = [
            ("day_lunes", "L", "Lunes", ["Cuádriceps", "Glúteos"], 35, 300),
            ("day_martes", "M", "Martes", ["Pectoral", "Hombros"], 40, 330),
            ("day_miercoles", "X", "Miércoles", ["Cuerpo completo"], 35, 290),
            ("day_jueves", "J", "Jueves", ["Espalda", "Core"], 38, 310),
            ("day_viernes", "V", "Viernes", ["Cuerpo completo"], 42, 360),
            ("day_sabado", "S", "Sábado", ["Brazos", "Hombros"], 30, 250),
            ("day_domingo", "D", "Domingo", [], 0, 0)
        ]
        
        var generatedDays: [DailyWorkout] = []
        var trainingDayCounter = 1
        
        for (index, t) in baseDays.enumerated() {
            let isTrainingDay = activeDayIndices.contains(index)
            let isToday = (t.id == todayId)
            
            if isTrainingDay {
                let workoutTitle = onlyBodyweight
                    ? currentVariantData.bw[min(index, currentVariantData.bw.count - 1)]
                    : currentVariantData.gym[min(index, currentVariantData.gym.count - 1)]
                
                let exercises: [Exercise]
                if onlyBodyweight {
                    exercises = makeBodyweightExercises(dayIndex: index, variant: normalizedVariant, dayId: t.id)
                } else {
                    exercises = makeGymExercises(dayIndex: index, variant: normalizedVariant, dayId: t.id)
                }
                
                generatedDays.append(
                    DailyWorkout(
                        id: t.id,
                        dayOfWeekLetter: t.letter,
                        dayOfWeekName: t.name,
                        dayNumberInPlan: trainingDayCounter,
                        title: workoutTitle,
                        summary: onlyBodyweight
                            ? "Rutina enfocada en \(currentVariantData.focus.lowercased()) con autocarga y control estricto."
                            : "Rutina estructurada con mancuernas para \(currentVariantData.focus.lowercased()).",
                        targetMinutes: t.mins,
                        targetCalories: t.cals,
                        muscleGroups: t.muscles,
                        status: isToday ? .today : .planned,
                        exercises: exercises
                    )
                )
                trainingDayCounter += 1
            } else {
                generatedDays.append(
                    DailyWorkout(
                        id: t.id,
                        dayOfWeekLetter: t.letter,
                        dayOfWeekName: t.name,
                        dayNumberInPlan: nil,
                        title: "Descanso",
                        summary: "Día programado para recuperación neuromuscular y descanso.",
                        targetMinutes: 0,
                        targetCalories: 0,
                        muscleGroups: [],
                        status: .rest,
                        exercises: []
                    )
                )
            }
        }
        
        return WorkoutPlan(
            id: "plan_v\(normalizedVariant)_\(UUID().uuidString.prefix(6))",
            title: "Tu semana · \(currentVariantData.focus)",
            weekNumber: 1 + normalizedVariant,
            days: generatedDays,
            createdAt: Date()
        )
    }
    
    /// Genera ejercicios de autocarga (peso corporal) específicos por día y variante (BUG-13, BUG-14, BUG-19).
    private static func makeBodyweightExercises(dayIndex: Int, variant: Int, dayId: String) -> [Exercise] {
        switch variant {
        case 1:
            // Variante 1: Hipertrofia Funcional y Potencia
            switch dayIndex {
            case 0: // Lunes
                return [
                    Exercise(id: "ex_bw_\(dayId)_1", name: "Sentadilla con salto amortiguada", summary: "3 series · 10 reps", targetValueText: "Corporal", coachTip: "Aterriza de puntillas a talón flexionando rodillas suavemente.", sets: makeSets(count: 3, kilos: 0, reps: 10, rest: 60), isCompleted: false, equipmentType: .bodyweight, metricUnit: .reps),
                    Exercise(id: "ex_bw_\(dayId)_2", name: "Zancada hacia atrás explosiva", summary: "3 series · 10 reps/lado", targetValueText: "Corporal", coachTip: "Empuja con fuerza desde el talón delantero para volver arriba.", sets: makeSets(count: 3, kilos: 0, reps: 10, rest: 60), isCompleted: false, equipmentType: .bodyweight, metricUnit: .repsPerSide),
                    Exercise(id: "ex_bw_\(dayId)_3", name: "Plancha Spiderman", summary: "3 series · 35 s", targetValueText: "Corporal", coachTip: "Lleva la rodilla hacia el codo lateral sin elevar la cadera.", sets: makeSets(count: 3, kilos: 0, reps: 35, rest: 45), isCompleted: false, equipmentType: .bodyweight, metricUnit: .seconds, isTimed: true)
                ]
            case 1: // Martes
                return [
                    Exercise(id: "ex_bw_\(dayId)_1", name: "Flexiones declinadas", summary: "3 series · 10 reps", targetValueText: "Corporal", coachTip: "Pies elevados sobre sofá o banco. Codos a 45 grados del torso.", sets: makeSets(count: 3, kilos: 0, reps: 10, rest: 60), isCompleted: false, equipmentType: .bodyweight, metricUnit: .reps),
                    Exercise(id: "ex_bw_\(dayId)_2", name: "Fondos entre dos sillas", summary: "3 series · 10 reps", targetValueText: "Corporal", coachTip: "Baja hasta que los hombros queden alineados con los codos.", sets: makeSets(count: 3, kilos: 0, reps: 10, rest: 60), isCompleted: false, equipmentType: .bodyweight, metricUnit: .reps),
                    Exercise(id: "ex_bw_\(dayId)_3", name: "Plancha lateral dinámica", summary: "3 series · 30 s", targetValueText: "Corporal", coachTip: "Eleva y desciende la cadera controlando la contracción del oblicuo.", sets: makeSets(count: 3, kilos: 0, reps: 30, rest: 45), isCompleted: false, equipmentType: .bodyweight, metricUnit: .seconds, isTimed: true)
                ]
            default:
                return [
                    Exercise(id: "ex_bw_\(dayId)_1", name: "Sentadilla cosaca alterna", summary: "3 series · 8 reps/lado", targetValueText: "Corporal", coachTip: "Desplaza el peso a un lado con talón apoyado y el otro pie en punta.", sets: makeSets(count: 3, kilos: 0, reps: 8, rest: 60), isCompleted: false, equipmentType: .bodyweight, metricUnit: .repsPerSide),
                    Exercise(id: "ex_bw_\(dayId)_2", name: "Flexiones arquero asistidas", summary: "3 series · 8 reps/lado", targetValueText: "Corporal", coachTip: "Carga el peso en un brazo mientras el otro asiste estirado.", sets: makeSets(count: 3, kilos: 0, reps: 8, rest: 60), isCompleted: false, equipmentType: .bodyweight, metricUnit: .repsPerSide),
                    Exercise(id: "ex_bw_\(dayId)_3", name: "Dead bug con tensión isométrica", summary: "3 series · 40 s", targetValueText: "Corporal", coachTip: "Zona lumbar pegada firmemente al suelo en todo el recorrido.", sets: makeSets(count: 3, kilos: 0, reps: 40, rest: 45), isCompleted: false, equipmentType: .bodyweight, metricUnit: .seconds, isTimed: true)
                ]
            }
        case 2:
            // Variante 2: Resistencia Metabólica y Core
            switch dayIndex {
            case 0: // Lunes
                return [
                    Exercise(id: "ex_bw_\(dayId)_1", name: "Sentadillas aéreas de ritmo continuo", summary: "3 series · 15 reps", targetValueText: "Corporal", coachTip: "Mantén un ritmo fluido sin bloquear las rodillas arriba.", sets: makeSets(count: 3, kilos: 0, reps: 15, rest: 45), isCompleted: false, equipmentType: .bodyweight, metricUnit: .reps),
                    Exercise(id: "ex_bw_\(dayId)_2", name: "Paso de patinador lateral", summary: "3 series · 12 reps/lado", targetValueText: "Corporal", coachTip: "Salta lateralmente amortiguando en una sola pierna.", sets: makeSets(count: 3, kilos: 0, reps: 12, rest: 45), isCompleted: false, equipmentType: .bodyweight, metricUnit: .repsPerSide),
                    Exercise(id: "ex_bw_\(dayId)_3", name: "Mountain climbers continuos", summary: "3 series · 40 s", targetValueText: "Corporal", coachTip: "Cadera baja y rodillas rápidas hacia el pecho sin rebotar.", sets: makeSets(count: 3, kilos: 0, reps: 40, rest: 45), isCompleted: false, equipmentType: .bodyweight, metricUnit: .seconds, isTimed: true)
                ]
            case 1: // Martes
                return [
                    Exercise(id: "ex_bw_\(dayId)_1", name: "Flexiones escalonadas alternas", summary: "3 series · 12 reps", targetValueText: "Corporal", coachTip: "Una mano adelantada y otra retrasada; alterna posición en cada repetición.", sets: makeSets(count: 3, kilos: 0, reps: 12, rest: 45), isCompleted: false, equipmentType: .bodyweight, metricUnit: .reps),
                    Exercise(id: "ex_bw_\(dayId)_2", name: "Pike push-ups dinámicos", summary: "3 series · 10 reps", targetValueText: "Corporal", coachTip: "Cabeza baja hacia el vértice de las manos enfatizando hombro.", sets: makeSets(count: 3, kilos: 0, reps: 10, rest: 45), isCompleted: false, equipmentType: .bodyweight, metricUnit: .reps),
                    Exercise(id: "ex_bw_\(dayId)_3", name: "Plancha con pasos laterales", summary: "3 series · 35 s", targetValueText: "Corporal", coachTip: "Abre y cierra pies manteniendo la pelvis perfectamente fija.", sets: makeSets(count: 3, kilos: 0, reps: 35, rest: 45), isCompleted: false, equipmentType: .bodyweight, metricUnit: .seconds, isTimed: true)
                ]
            default:
                return [
                    Exercise(id: "ex_bw_\(dayId)_1", name: "Burpees sin flexión (Sprawls)", summary: "3 series · 10 reps", targetValueText: "Corporal", coachTip: "Extiende las piernas atrás en tabla y vuelve a pie de un salto.", sets: makeSets(count: 3, kilos: 0, reps: 10, rest: 45), isCompleted: false, equipmentType: .bodyweight, metricUnit: .reps),
                    Exercise(id: "ex_bw_\(dayId)_2", name: "Sentadilla con elevación de talones", summary: "3 series · 15 reps", targetValueText: "Corporal", coachTip: "Sube explosivo acabando de puntillas sobre los gemelos.", sets: makeSets(count: 3, kilos: 0, reps: 15, rest: 45), isCompleted: false, equipmentType: .bodyweight, metricUnit: .reps),
                    Exercise(id: "ex_bw_\(dayId)_3", name: "Bicycle crunches rítmicos", summary: "3 series · 40 s", targetValueText: "Corporal", coachTip: "Giro de torso completo llevando el hombro hacia la rodilla contraria.", sets: makeSets(count: 3, kilos: 0, reps: 40, rest: 45), isCompleted: false, equipmentType: .bodyweight, metricUnit: .seconds, isTimed: true)
                ]
            }
        default:
            // Variante 0: Fuerza y Estabilidad (Predeterminada)
            switch dayIndex {
            case 0: // Lunes
                return [
                    Exercise(id: "ex_bw_\(dayId)_1", name: "Sentadilla profunda isométrica", summary: "3 series · 12 reps", targetValueText: "Corporal", coachTip: "Baja con control y mantén la tensión en el punto más bajo.", sets: makeSets(count: 3, kilos: 0, reps: 12, rest: 60), isCompleted: false, equipmentType: .bodyweight, metricUnit: .reps),
                    Exercise(id: "ex_bw_\(dayId)_2", name: "Zancadas dinámicas", summary: "3 series · 10 reps/lado", targetValueText: "Corporal", coachTip: "Espalda erguida y rodilla trasera casi tocando el suelo.", sets: makeSets(count: 3, kilos: 0, reps: 10, rest: 60), isCompleted: false, equipmentType: .bodyweight, metricUnit: .repsPerSide),
                    Exercise(id: "ex_bw_\(dayId)_3", name: "Plancha con toque de hombros", summary: "3 series · 40 s", targetValueText: "Corporal", coachTip: "Caderas estables, no dejes que el cuerpo balancee hacia los lados.", sets: makeSets(count: 3, kilos: 0, reps: 40, rest: 45), isCompleted: false, equipmentType: .bodyweight, metricUnit: .seconds, isTimed: true)
                ]
            case 1: // Martes
                return [
                    Exercise(id: "ex_bw_\(dayId)_1", name: "Flexiones de pecho controladas", summary: "3 series · 12 reps", targetValueText: "Corporal", coachTip: "Baja en 3 segundos y empuja con fuerza desde el pectoral.", sets: makeSets(count: 3, kilos: 0, reps: 12, rest: 60), isCompleted: false, equipmentType: .bodyweight, metricUnit: .reps),
                    Exercise(id: "ex_bw_\(dayId)_2", name: "Fondos en silla o banco", summary: "3 series · 10 reps", targetValueText: "Corporal", coachTip: "Codos hacia atrás cerca del cuerpo, sin abrir hacia fuera.", sets: makeSets(count: 3, kilos: 0, reps: 10, rest: 60), isCompleted: false, equipmentType: .bodyweight, metricUnit: .reps),
                    Exercise(id: "ex_bw_\(dayId)_3", name: "Plancha abdominal frontal", summary: "3 series · 45 s", targetValueText: "Corporal", coachTip: "Glúteos y abdomen en tensión constante, línea recta perfecta.", sets: makeSets(count: 3, kilos: 0, reps: 45, rest: 45), isCompleted: false, equipmentType: .bodyweight, metricUnit: .seconds, isTimed: true)
                ]
            default:
                return [
                    Exercise(id: "ex_bw_\(dayId)_1", name: "Sentadilla sumo isométrica", summary: "3 series · 12 reps", targetValueText: "Corporal", coachTip: "Pies más anchos que hombros con puntas a 45 grados para aductor y glúteo.", sets: makeSets(count: 3, kilos: 0, reps: 12, rest: 60), isCompleted: false, equipmentType: .bodyweight, metricUnit: .reps),
                    Exercise(id: "ex_bw_\(dayId)_2", name: "Flexiones pica para deltoides", summary: "3 series · 8 reps", targetValueText: "Corporal", coachTip: "Empuja con los hombros hacia arriba manteniendo la cadera alta.", sets: makeSets(count: 3, kilos: 0, reps: 8, rest: 60), isCompleted: false, equipmentType: .bodyweight, metricUnit: .reps),
                    Exercise(id: "ex_bw_\(dayId)_3", name: "Hollow body hold", summary: "3 series · 30 s", targetValueText: "Corporal", coachTip: "Brazos estirados atrás y piernas juntas flotando sobre el suelo.", sets: makeSets(count: 3, kilos: 0, reps: 30, rest: 45), isCompleted: false, equipmentType: .bodyweight, metricUnit: .seconds, isTimed: true)
                ]
            }
        }
    }
    
    /// Genera ejercicios con mancuernas/barra específicos por día y variante (BUG-19).
    private static func makeGymExercises(dayIndex: Int, variant: Int, dayId: String) -> [Exercise] {
        switch variant {
        case 1:
            // Variante 1: Hipertrofia Funcional con Mancuernas
            switch dayIndex {
            case 0:
                return [
                    Exercise(id: "ex_gym_\(dayId)_1", name: "Sentadilla frontal con mancuernas", summary: "3 series · 10 reps", targetValueText: "18 kg", coachTip: "Mancuernas apoyadas sobre hombros, torso muy vertical.", sets: makeSets(count: 3, kilos: 18, reps: 10, rest: 75), isCompleted: false, equipmentType: .dumbbells, metricUnit: .reps),
                    Exercise(id: "ex_gym_\(dayId)_2", name: "Zancadas traseras con mancuernas", summary: "3 series · 10 reps/lado", targetValueText: "14 kg", coachTip: "Da el paso hacia atrás manteniendo la rodilla delantera estable.", sets: makeSets(count: 3, kilos: 14, reps: 10, rest: 60), isCompleted: false, equipmentType: .dumbbells, metricUnit: .repsPerSide),
                    Exercise(id: "ex_gym_\(dayId)_3", name: "Elevación de talones a una pierna", summary: "3 series · 14 reps/lado", targetValueText: "10 kg", coachTip: "Pausa en contracción máxima arriba sobre la bola del pie.", sets: makeSets(count: 3, kilos: 10, reps: 14, rest: 60), isCompleted: false, equipmentType: .dumbbells, metricUnit: .repsPerSide)
                ]
            case 1:
                return [
                    Exercise(id: "ex_gym_\(dayId)_1", name: "Press inclinado con mancuernas", summary: "3 series · 10 reps", targetValueText: "16 kg", coachTip: "Apertura a 45 grados y empuja reuniendo las mancuernas arriba.", sets: makeSets(count: 3, kilos: 16, reps: 10, rest: 75), isCompleted: false, equipmentType: .dumbbells, metricUnit: .reps),
                    Exercise(id: "ex_gym_\(dayId)_2", name: "Remo al pecho con mancuernas", summary: "3 series · 12 reps", targetValueText: "14 kg", coachTip: "Espalda paralela al suelo, codos rozando costillas.", sets: makeSets(count: 3, kilos: 14, reps: 12, rest: 60), isCompleted: false, equipmentType: .dumbbells, metricUnit: .reps),
                    Exercise(id: "ex_gym_\(dayId)_3", name: "Pájaros posteriores", summary: "3 series · 14 reps", targetValueText: "6 kg", coachTip: "Separa los brazos como alas activando la parte posterior del hombro.", sets: makeSets(count: 3, kilos: 6, reps: 14, rest: 60), isCompleted: false, equipmentType: .dumbbells, metricUnit: .reps)
                ]
            default:
                return [
                    Exercise(id: "ex_gym_\(dayId)_1", name: "Press Arnold de pie", summary: "3 series · 10 reps", targetValueText: "12 kg", coachTip: "Gira las palmas de mirar al pecho a mirar al frente en la subida.", sets: makeSets(count: 3, kilos: 12, reps: 10, rest: 75), isCompleted: false, equipmentType: .dumbbells, metricUnit: .reps),
                    Exercise(id: "ex_gym_\(dayId)_2", name: "Curl martillo con mancuernas", summary: "3 series · 12 reps", targetValueText: "10 kg", coachTip: "Palmas enfrentadas en posición neutra durante todo el movimiento.", sets: makeSets(count: 3, kilos: 10, reps: 12, rest: 60), isCompleted: false, equipmentType: .dumbbells, metricUnit: .reps),
                    Exercise(id: "ex_gym_\(dayId)_3", name: "Plancha con arrastre de mancuerna", summary: "3 series · 35 s", targetValueText: "8 kg", coachTip: "Arrastra la mancuerna por el suelo por debajo del torso con la mano contraria.", sets: makeSets(count: 3, kilos: 8, reps: 35, rest: 45), isCompleted: false, equipmentType: .dumbbells, metricUnit: .seconds, isTimed: true)
                ]
            }
        case 2:
            // Variante 2: Resistencia Metabólica con Mancuernas
            switch dayIndex {
            case 0:
                return [
                    Exercise(id: "ex_gym_\(dayId)_1", name: "Goblet squat dinámico", summary: "3 series · 14 reps", targetValueText: "18 kg", coachTip: "Mancuerna pegada al pecho, cadencia rápida y controlada.", sets: makeSets(count: 3, kilos: 18, reps: 14, rest: 60), isCompleted: false, equipmentType: .dumbbells, metricUnit: .reps),
                    Exercise(id: "ex_gym_\(dayId)_2", name: "Mancuerna swing a dos manos", summary: "3 series · 15 reps", targetValueText: "16 kg", coachTip: "Impulso potente de cadera, no levantes con los hombros.", sets: makeSets(count: 3, kilos: 16, reps: 15, rest: 60), isCompleted: false, equipmentType: .dumbbells, metricUnit: .reps),
                    Exercise(id: "ex_gym_\(dayId)_3", name: "Zancadas dinámicas alternas", summary: "3 series · 12 reps/lado", targetValueText: "10 kg", coachTip: "Paso continuo hacia adelante manteniendo ritmo metabólico.", sets: makeSets(count: 3, kilos: 10, reps: 12, rest: 60), isCompleted: false, equipmentType: .dumbbells, metricUnit: .repsPerSide)
                ]
            case 1:
                return [
                    Exercise(id: "ex_gym_\(dayId)_1", name: "Thruster con mancuernas", summary: "3 series · 10 reps", targetValueText: "12 kg", coachTip: "Enlaza la sentadilla directamente con el empuje de hombro arriba.", sets: makeSets(count: 3, kilos: 12, reps: 10, rest: 60), isCompleted: false, equipmentType: .dumbbells, metricUnit: .reps),
                    Exercise(id: "ex_gym_\(dayId)_2", name: "Remo de renegado alterno", summary: "3 series · 8 reps/lado", targetValueText: "12 kg", coachTip: "En posición de plancha, rema un brazo sin rotar la pelvis.", sets: makeSets(count: 3, kilos: 12, reps: 8, rest: 60), isCompleted: false, equipmentType: .dumbbells, metricUnit: .repsPerSide),
                    Exercise(id: "ex_gym_\(dayId)_3", name: "Plancha isométrica sobre mancuernas", summary: "3 series · 40 s", targetValueText: "Corporal", coachTip: "Agarre neutro en mancuernas activando antebrazo y hombro.", sets: makeSets(count: 3, kilos: 0, reps: 40, rest: 45), isCompleted: false, equipmentType: .bodyweight, metricUnit: .seconds, isTimed: true)
                ]
            default:
                return [
                    Exercise(id: "ex_gym_\(dayId)_1", name: "Clean & Press con mancuernas", summary: "3 series · 10 reps", targetValueText: "12 kg", coachTip: "Carga desde rodillas al hombro y empuja de inmediato.", sets: makeSets(count: 3, kilos: 12, reps: 10, rest: 60), isCompleted: false, equipmentType: .dumbbells, metricUnit: .reps),
                    Exercise(id: "ex_gym_\(dayId)_2", name: "Peso muerto rumano con remate", summary: "3 series · 12 reps", targetValueText: "20 kg", coachTip: "Cadera atrás y al subir contrae glúteo fuertemente.", sets: makeSets(count: 3, kilos: 20, reps: 12, rest: 60), isCompleted: false, equipmentType: .dumbbells, metricUnit: .reps),
                    Exercise(id: "ex_gym_\(dayId)_3", name: "Farmer walk en el sitio", summary: "3 series · 45 s", targetValueText: "16 kg", coachTip: "Camina elevando rodillas con una mancuerna en cada mano.", sets: makeSets(count: 3, kilos: 16, reps: 45, rest: 45), isCompleted: false, equipmentType: .dumbbells, metricUnit: .seconds, isTimed: true)
                ]
            }
        default:
            // Variante 0: Fuerza y Estabilidad con Mancuernas
            switch dayIndex {
            case 0:
                return [
                    Exercise(id: "ex_gym_\(dayId)_1", name: "Sentadilla búlgara con mancuernas", summary: "3 series · 10 reps", targetValueText: "14 kg", coachTip: "Mantén el peso centrado y una trayectoria fluida.", sets: makeSets(count: 3, kilos: 14, reps: 10, rest: 75), isCompleted: false, equipmentType: .dumbbells, metricUnit: .repsPerSide),
                    Exercise(id: "ex_gym_\(dayId)_2", name: "Peso muerto rumano", summary: "3 series · 12 reps", targetValueText: "16 kg", coachTip: "Bisagra de cadera limpia, espalda completamente neutra.", sets: makeSets(count: 3, kilos: 16, reps: 12, rest: 75), isCompleted: false, equipmentType: .dumbbells, metricUnit: .reps),
                    Exercise(id: "ex_gym_\(dayId)_3", name: "Elevación de talones con peso", summary: "3 series · 15 reps", targetValueText: "16 kg", coachTip: "Aguanta un segundo arriba en la contracción de gemelos.", sets: makeSets(count: 3, kilos: 16, reps: 15, rest: 60), isCompleted: false, equipmentType: .dumbbells, metricUnit: .reps)
                ]
            case 1:
                return [
                    Exercise(id: "ex_gym_\(dayId)_1", name: "Press militar con mancuernas", summary: "3 series · 10 reps", targetValueText: "14 kg", coachTip: "Core apretado, sube vertical sin arquear la zona lumbar.", sets: makeSets(count: 3, kilos: 14, reps: 10, rest: 75), isCompleted: false, equipmentType: .dumbbells, metricUnit: .reps),
                    Exercise(id: "ex_gym_\(dayId)_2", name: "Press de banca o suelo con mancuernas", summary: "3 series · 10 reps", targetValueText: "16 kg", coachTip: "Controla la bajada en 2-3 segundos y empuja con potencia.", sets: makeSets(count: 3, kilos: 16, reps: 10, rest: 75), isCompleted: false, equipmentType: .dumbbells, metricUnit: .reps),
                    Exercise(id: "ex_gym_\(dayId)_3", name: "Elevaciones laterales", summary: "3 series · 15 reps", targetValueText: "6 kg", coachTip: "Pausa en la contracción, codos a la altura de los hombros.", sets: makeSets(count: 3, kilos: 6, reps: 15, rest: 60), isCompleted: false, equipmentType: .dumbbells, metricUnit: .reps)
                ]
            default:
                return [
                    Exercise(id: "ex_gym_\(dayId)_1", name: "Remo unilateral con mancuerna", summary: "3 series · 10 reps", targetValueText: "18 kg", coachTip: "Tira llevando el codo hacia la cadera, sin girar el torso.", sets: makeSets(count: 3, kilos: 18, reps: 10, rest: 75), isCompleted: false, equipmentType: .dumbbells, metricUnit: .repsPerSide),
                    Exercise(id: "ex_gym_\(dayId)_2", name: "Curl de bíceps alterno", summary: "3 series · 12 reps", targetValueText: "10 kg", coachTip: "Codos pegados al cuerpo, supinación completa en la subida.", sets: makeSets(count: 3, kilos: 10, reps: 12, rest: 60), isCompleted: false, equipmentType: .dumbbells, metricUnit: .repsPerSide),
                    Exercise(id: "ex_gym_\(dayId)_3", name: "Plancha abdominal frontal", summary: "3 series · 45 s", targetValueText: "Corporal", coachTip: "Glúteos y abdomen en tensión constante, línea recta perfecta.", sets: makeSets(count: 3, kilos: 0, reps: 45, rest: 45), isCompleted: false, equipmentType: .bodyweight, metricUnit: .seconds, isTimed: true)
                ]
            }
        }
    }
    
    private static func makeSets(count: Int, kilos: Double, reps: Int, rest: Int) -> [WorkoutSet] {
        (1...count).map { s in
            WorkoutSet(
                setNumber: s,
                targetKilos: kilos,
                targetReps: reps,
                actualKilos: kilos > 0 ? kilos : nil,
                actualReps: reps,
                isCompleted: false,
                restSeconds: rest
            )
        }
    }
}
