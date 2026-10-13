import Foundation

/// Plan semanal generado por la IA (guia-diseño.md §4 Pantalla 3 y 6).
struct WorkoutPlan: Identifiable, Codable, Equatable {
    var id: String
    var title: String
    var weekNumber: Int
    var days: [DailyWorkout]
    var createdAt: Date
    
    var todaysWorkout: DailyWorkout? {
        days.first { $0.status == .today }
    }
}

extension WorkoutPlan {
    /// Mock idéntico a las capturas de Figma (4 días semanales con "Pierna y glúteo" hoy).
    static let mockWeekPlan = WorkoutPlan(
        id: "plan_mock_semana_4",
        title: "Tu semana",
        weekNumber: 4,
        days: [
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
                status: .today,
                exercises: [
                    Exercise(
                        id: "ex_1",
                        name: "Sentadilla búlgara",
                        summary: "3 series · 10 reps",
                        targetValueText: "16 kg",
                        coachTip: "Pie adelantado firme, torso ligeramente inclinado para enfatizar glúteo.",
                        sets: [
                            WorkoutSet(setNumber: 1, targetKilos: 16, targetReps: 10, actualKilos: 16, actualReps: 10, isCompleted: true),
                            WorkoutSet(setNumber: 2, targetKilos: 16, targetReps: 10, actualKilos: 16, actualReps: 10, isCompleted: true),
                            WorkoutSet(setNumber: 3, targetKilos: 16, targetReps: 10, actualKilos: 16, actualReps: 10, isCompleted: true)
                        ],
                        isCompleted: true
                    ),
                    Exercise(
                        id: "ex_2",
                        name: "Zancadas alternas",
                        summary: "3 series · 12 reps",
                        targetValueText: "14 kg",
                        coachTip: "Zancadas controladas. La rodilla delantera no pasa de la punta del pie, torso erguido.",
                        sets: [
                            WorkoutSet(setNumber: 1, targetKilos: 14, targetReps: 12, actualKilos: 14, actualReps: 12, isCompleted: true),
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
                            WorkoutSet(setNumber: 1, targetKilos: 32, targetReps: 8),
                            WorkoutSet(setNumber: 2, targetKilos: 32, targetReps: 8),
                            WorkoutSet(setNumber: 3, targetKilos: 32, targetReps: 8),
                            WorkoutSet(setNumber: 4, targetKilos: 32, targetReps: 8)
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
                            WorkoutSet(setNumber: 1, targetKilos: 0, targetReps: 15),
                            WorkoutSet(setNumber: 2, targetKilos: 0, targetReps: 15),
                            WorkoutSet(setNumber: 3, targetKilos: 0, targetReps: 15)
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
                status: .planned,
                exercises: []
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
                status: .planned,
                exercises: []
            ),
            DailyWorkout(
                id: "day_viernes",
                dayOfWeekLetter: "V",
                dayOfWeekName: "Viernes",
                dayNumberInPlan: 4,
                title: "Full body acondicionamiento",
                summary: "Circuitos metabólicos y ejercicios multiarticulares.",
                targetMinutes: 45,
                targetCalories: 390,
                muscleGroups: ["Cuerpo completo"],
                status: .planned,
                exercises: []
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
        ],
        createdAt: Date()
    )
}
