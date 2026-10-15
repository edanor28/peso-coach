import Foundation

/// Plan semanal generado por la IA (guia-diseño.md §4 Pantalla 3 y 6).
struct WorkoutPlan: Identifiable, Codable, Equatable {
    var id: String
    var title: String
    var weekNumber: Int
    var days: [DailyWorkout]
    var createdAt: Date
    
    var todaysWorkout: DailyWorkout? {
        let todayId = WorkoutPlan.currentDayId()
        return days.first { $0.id == todayId } ?? days.first { $0.status == .today } ?? days.first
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
                        isCompleted: false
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
                        isCompleted: false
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
                        isCompleted: false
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
                        isCompleted: false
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
                        isCompleted: false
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
                        isCompleted: false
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
                        isCompleted: false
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
                        isCompleted: false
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
                        isCompleted: false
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
                        isCompleted: false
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
    
    /// Genera una rutina personalizada según los parámetros del perfil de usuario (días y material).
    static func generateCustomPlan(for profile: UserProfile) -> WorkoutPlan {
        let onlyBodyweight = profile.availableEquipment.contains("Solo peso corporal") || profile.availableEquipment.isEmpty
        let requestedDays = min(6, max(2, profile.daysPerWeek))
        let todayId = WorkoutPlan.currentDayId()
        
        // Asignación de días según la cantidad elegida
        // 2 días: Lunes y Jueves
        // 3 días: Lunes, Miércoles, Viernes
        // 4 días: Lunes, Martes, Jueves, Viernes
        // 5 días: Lunes, Martes, Miércoles, Jueves, Viernes
        // 6 días: Lunes a Sábado
        let activeDayIndices: [Int]
        switch requestedDays {
        case 2: activeDayIndices = [0, 3]
        case 3: activeDayIndices = [0, 2, 4]
        case 4: activeDayIndices = [0, 1, 3, 4]
        case 5: activeDayIndices = [0, 1, 2, 3, 4]
        case 6: activeDayIndices = [0, 1, 2, 3, 4, 5]
        default: activeDayIndices = [0, 1, 3, 4]
        }
        
        let dayTemplates: [(id: String, letter: String, name: String, title: String, muscles: [String], mins: Int, cals: Int)] = [
            ("day_lunes", "L", "Lunes", onlyBodyweight ? "Piernas y glúteos peso corporal" : "Pierna y glúteo", ["Cuádriceps", "Glúteos"], 35, 300),
            ("day_martes", "M", "Martes", onlyBodyweight ? "Empuje y core" : "Torso y empuje", ["Pectoral", "Hombros"], 40, 330),
            ("day_miercoles", "X", "Miércoles", onlyBodyweight ? "Acondicionamiento metabólico" : "Cuerpo completo y fuerza", ["Cuerpo completo"], 35, 290),
            ("day_jueves", "J", "Jueves", onlyBodyweight ? "Tracción y espalda funcional" : "Tracción y core", ["Espalda", "Core"], 38, 310),
            ("day_viernes", "V", "Viernes", onlyBodyweight ? "Circuito alta intensidad" : "Cuerpo completo y acondicionamiento", ["Cuerpo completo"], 42, 360),
            ("day_sabado", "S", "Sábado", onlyBodyweight ? "Movilidad y resistencia" : "Torso y brazos", ["Brazos", "Hombros"], 30, 250),
            ("day_domingo", "D", "Domingo", "Descanso", [], 0, 0)
        ]
        
        var generatedDays: [DailyWorkout] = []
        var trainingDayCounter = 1
        
        for (index, t) in dayTemplates.enumerated() {
            let isTrainingDay = activeDayIndices.contains(index)
            let isToday = (t.id == todayId)
            
            if isTrainingDay {
                let exercises: [Exercise]
                if onlyBodyweight {
                    exercises = [
                        Exercise(
                            id: "ex_bw_\(t.id)_1",
                            name: index % 2 == 0 ? "Sentadilla profunda isométrica" : "Flexiones de pecho",
                            summary: "3 series · 12 reps",
                            targetValueText: "Corporal",
                            coachTip: "Baja con control y mantén la tensión en el punto más bajo.",
                            sets: [
                                WorkoutSet(setNumber: 1, targetKilos: 0, targetReps: 12, isCompleted: false),
                                WorkoutSet(setNumber: 2, targetKilos: 0, targetReps: 12, isCompleted: false),
                                WorkoutSet(setNumber: 3, targetKilos: 0, targetReps: 12, isCompleted: false)
                            ],
                            isCompleted: false
                        ),
                        Exercise(
                            id: "ex_bw_\(t.id)_2",
                            name: index % 2 == 0 ? "Zancadas dinámicas" : "Fondos en silla o banco",
                            summary: "3 series · 10 reps",
                            targetValueText: "Corporal",
                            coachTip: "Espalda erguida y rodilla trasera casi tocando el suelo.",
                            sets: [
                                WorkoutSet(setNumber: 1, targetKilos: 0, targetReps: 10, isCompleted: false),
                                WorkoutSet(setNumber: 2, targetKilos: 0, targetReps: 10, isCompleted: false),
                                WorkoutSet(setNumber: 3, targetKilos: 0, targetReps: 10, isCompleted: false)
                            ],
                            isCompleted: false
                        ),
                        Exercise(
                            id: "ex_bw_\(t.id)_3",
                            name: "Plancha con toque de hombros",
                            summary: "3 series · 40 s",
                            targetValueText: "Corporal",
                            coachTip: "Caderas estables, no dejes que el cuerpo balancee hacia los lados.",
                            sets: [
                                WorkoutSet(setNumber: 1, targetKilos: 0, targetReps: 40, isCompleted: false),
                                WorkoutSet(setNumber: 2, targetKilos: 0, targetReps: 40, isCompleted: false),
                                WorkoutSet(setNumber: 3, targetKilos: 0, targetReps: 40, isCompleted: false)
                            ],
                            isCompleted: false
                        )
                    ]
                } else {
                    exercises = [
                        Exercise(
                            id: "ex_db_\(t.id)_1",
                            name: index % 2 == 0 ? "Sentadilla búlgara con mancuernas" : "Press de banca o suelo con mancuernas",
                            summary: "3 series · 10 reps",
                            targetValueText: "14 kg",
                            coachTip: "Mantén el peso centrado y una trayectoria fluida.",
                            sets: [
                                WorkoutSet(setNumber: 1, targetKilos: 14, targetReps: 10, isCompleted: false),
                                WorkoutSet(setNumber: 2, targetKilos: 14, targetReps: 10, isCompleted: false),
                                WorkoutSet(setNumber: 3, targetKilos: 14, targetReps: 10, isCompleted: false)
                            ],
                            isCompleted: false
                        ),
                        Exercise(
                            id: "ex_db_\(t.id)_2",
                            name: index % 2 == 0 ? "Peso muerto rumano" : "Remo con mancuernas",
                            summary: "3 series · 12 reps",
                            targetValueText: "16 kg",
                            coachTip: "Bisagra de cadera limpia, espalda completamente neutra.",
                            sets: [
                                WorkoutSet(setNumber: 1, targetKilos: 16, targetReps: 12, isCompleted: false),
                                WorkoutSet(setNumber: 2, targetKilos: 16, targetReps: 12, isCompleted: false),
                                WorkoutSet(setNumber: 3, targetKilos: 16, targetReps: 12, isCompleted: false)
                            ],
                            isCompleted: false
                        ),
                        Exercise(
                            id: "ex_db_\(t.id)_3",
                            name: "Elevaciones laterales",
                            summary: "3 series · 15 reps",
                            targetValueText: "6 kg",
                            coachTip: "Pausa en la contracción, codos a la altura de los hombros.",
                            sets: [
                                WorkoutSet(setNumber: 1, targetKilos: 6, targetReps: 15, isCompleted: false),
                                WorkoutSet(setNumber: 2, targetKilos: 6, targetReps: 15, isCompleted: false),
                                WorkoutSet(setNumber: 3, targetKilos: 6, targetReps: 15, isCompleted: false)
                            ],
                            isCompleted: false
                        )
                    ]
                }
                
                generatedDays.append(
                    DailyWorkout(
                        id: t.id,
                        dayOfWeekLetter: t.letter,
                        dayOfWeekName: t.name,
                        dayNumberInPlan: trainingDayCounter,
                        title: t.title,
                        summary: onlyBodyweight ? "Rutina enfocada en control muscular, equilibrio y tensión continua con peso corporal." : "Rutina calibrada con sobrecarga progresiva y descansos estructurados.",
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
            id: "plan_\(UUID().uuidString.prefix(8))",
            title: "Tu semana",
            weekNumber: 1,
            days: generatedDays,
            createdAt: Date()
        )
    }
}
