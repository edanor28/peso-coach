import Foundation

/// Categoría de ejercicio para el motor de sobrecarga adaptativa (multiarticular, accesorio, calistenia, isométrico).
enum ExerciseProgressionCategory: String, Codable {
    case compound       // Sentadillas, peso muerto, press banca/militar, remo
    case accessory      // Elevaciones laterales, curl bíceps, tríceps, elevación talones
    case calisthenics   // Flexiones, zancadas corporales, dominadas
    case isometric      // Plancha, hollow body, sentadilla isométrica
}

/// Ajuste individual calculado por el motor de sobrecarga progresiva adaptativa.
struct ProgressionAdjustment: Identifiable, Equatable {
    var id: String { exerciseId }
    var exerciseId: String
    var exerciseName: String
    var category: ExerciseProgressionCategory
    var currentKilos: Double
    var nextKilos: Double
    var currentReps: Int
    var nextReps: Int
    var isTimed: Bool
    var progressionDeltaText: String   // Ej: "+2 kg", "+2 reps", "+5 s", "Consolidar"
    var summaryBadgeText: String       // Ej: "Próx: 18 kg (+2 kg)", "Próx: 14 reps (+2)", "Consolidar 16 kg"
    var isPositive: Bool
    var reasonText: String
}

/// Motor de Sobrecarga Progresiva Adaptativa basado en autorregulación RPE/RIR (Propuesta Subagente 3).
struct AdaptiveProgressionEngine {
    
    /// Clasifica el tipo de ejercicio para aplicar el escalón de carga adecuado.
    static func categorize(exercise: Exercise) -> ExerciseProgressionCategory {
        if exercise.metricUnit == .seconds || exercise.isTimed {
            return .isometric
        }
        if exercise.isBodyweight {
            return .calisthenics
        }
        let lower = exercise.name.lowercased()
        if lower.contains("sentadilla") || lower.contains("squat") || lower.contains("peso muerto") || lower.contains("deadlift") || lower.contains("militar") || lower.contains("press") || lower.contains("remo") {
            return .compound
        }
        return .accessory
    }
    
    /// Calcula los ajustes adaptativos para cada ejercicio según el esfuerzo percibido y las series completadas.
    static func calculateAdjustments(
        workout: DailyWorkout,
        effort: PerceivedEffort
    ) -> [ProgressionAdjustment] {
        workout.exercises.map { exercise in
            calculateAdjustment(for: exercise, effort: effort)
        }
    }
    
    /// Calcula el ajuste para un ejercicio individual.
    static func calculateAdjustment(
        for exercise: Exercise,
        effort: PerceivedEffort
    ) -> ProgressionAdjustment {
        let category = categorize(exercise: exercise)
        let completedSets = exercise.sets.filter(\.isCompleted).count
        let totalSets = max(1, exercise.sets.count)
        let allSetsCompleted = completedSets >= totalSets
        
        // Carga y reps actuales base (de la última serie completada o la primera prescrita)
        let baseKilos = exercise.sets.last(where: \.isCompleted)?.actualKilos
            ?? exercise.sets.first?.targetKilos
            ?? 0.0
        let baseReps = exercise.sets.last(where: \.isCompleted)?.actualReps
            ?? exercise.sets.first?.targetReps
            ?? (exercise.isTimed ? 30 : 10)
        
        var nextKilos = baseKilos
        var nextReps = baseReps
        var deltaText = "Igual"
        var badgeText = ""
        var isPositive = false
        var reason = ""
        
        if !allSetsCompleted {
            // Sesión incompleta: no sobrecargar, consolidar volumen
            deltaText = "Consolidar"
            if exercise.isTimed {
                badgeText = "Consolidar \(baseReps) s"
            } else if exercise.isBodyweight {
                badgeText = "Consolidar \(baseReps) reps"
            } else {
                badgeText = "Consolidar \(String(format: "%.0f", baseKilos)) kg"
            }
            isPositive = false
            reason = "Se mantendrán los objetivos hasta completar todas las series con técnica limpia."
            return ProgressionAdjustment(
                exerciseId: exercise.id,
                exerciseName: exercise.name,
                category: category,
                currentKilos: baseKilos,
                nextKilos: nextKilos,
                currentReps: baseReps,
                nextReps: nextReps,
                isTimed: exercise.isTimed,
                progressionDeltaText: deltaText,
                summaryBadgeText: badgeText,
                isPositive: isPositive,
                reasonText: reason
            )
        }
        
        switch effort {
        case .easy:
            // RIR > 3: Gran margen de progresión
            switch category {
            case .compound:
                let delta = 2.0 // +2 kg en multiarticulares
                nextKilos = baseKilos + delta
                deltaText = "+\(String(format: "%.0f", delta)) kg"
                badgeText = "Próx: \(String(format: "%.0f", nextKilos)) kg (\(deltaText))"
                isPositive = true
                reason = "Completaste las series con holgura. Subimos 2 kg para mantener la adaptación neuromuscular."
            case .accessory:
                let delta = 1.0 // +1 kg en accesorios
                nextKilos = baseKilos + delta
                deltaText = "+1 kg"
                badgeText = "Próx: \(String(format: "%.0f", nextKilos)) kg (+1 kg)"
                isPositive = true
                reason = "Buen control en accesorio. Incremento mínimo de 1 kg para proteger articulaciones."
            case .calisthenics:
                let deltaReps = 2
                nextReps = baseReps + deltaReps
                deltaText = "+\(deltaReps) reps"
                badgeText = "Próx: \(nextReps) reps (+\(deltaReps))"
                isPositive = true
                reason = "Facilidad en autocarga. Añadimos 2 repeticiones por serie."
            case .isometric:
                let deltaSec = 5
                nextReps = baseReps + deltaSec
                deltaText = "+\(deltaSec) s"
                badgeText = "Próx: \(nextReps) s (+\(deltaSec) s)"
                isPositive = true
                reason = "Gran estabilidad de core. Extendemos 5 segundos la tensión isométrica."
            }
            
        case .justRight:
            // RIR 1-2: Estímulo óptimo (Sweet spot)
            switch category {
            case .compound:
                let delta = 1.0 // +1 kg progresivo
                nextKilos = baseKilos + delta
                deltaText = "+1 kg"
                badgeText = "Próx: \(String(format: "%.0f", nextKilos)) kg (+1 kg)"
                isPositive = true
                reason = "Estímulo perfecto en RIR 1-2. Incremento gradual de 1 kg para progresión continua."
            case .accessory:
                let deltaReps = 1
                nextReps = baseReps + deltaReps
                deltaText = "+1 rep"
                badgeText = "Próx: \(nextReps) reps (+1)"
                isPositive = true
                reason = "Añadimos 1 repetición para consolidar volumen antes del salto de peso."
            case .calisthenics:
                let deltaReps = 1
                nextReps = baseReps + deltaReps
                deltaText = "+1 rep"
                badgeText = "Próx: \(nextReps) reps (+1)"
                isPositive = true
                reason = "Añadimos 1 repetición con ritmo controlado y máxima calidad técnica."
            case .isometric:
                let deltaSec = 5
                nextReps = baseReps + deltaSec
                deltaText = "+5 s"
                badgeText = "Próx: \(nextReps) s (+5 s)"
                isPositive = true
                reason = "Buena resistencia. Sumamos 5 segundos al tiempo bajo tensión."
            }
            
        case .hard:
            // RIR 0 / Cerca del fallo: Consolidar carga sin fatigar
            nextKilos = baseKilos
            nextReps = baseReps
            deltaText = "Consolidar"
            if exercise.isTimed {
                badgeText = "Consolidar \(baseReps) s"
            } else if exercise.isBodyweight {
                badgeText = "Consolidar \(baseReps) reps"
            } else {
                badgeText = "Consolidar \(String(format: "%.0f", baseKilos)) kg"
            }
            isPositive = false
            reason = "Sesión muy exigente. Consolidaremos los mismos kilos la próxima semana para asentar la técnica."
        }
        
        return ProgressionAdjustment(
            exerciseId: exercise.id,
            exerciseName: exercise.name,
            category: category,
            currentKilos: baseKilos,
            nextKilos: nextKilos,
            currentReps: baseReps,
            nextReps: nextReps,
            isTimed: exercise.isTimed,
            progressionDeltaText: deltaText,
            summaryBadgeText: badgeText,
            isPositive: isPositive,
            reasonText: reason
        )
    }
    
    /// Mensaje dinámico del Coach IA para la tarjeta de resumen según el esfuerzo seleccionado.
    static func coachFeedback(
        for effort: PerceivedEffort,
        allCompleted: Bool,
        adjustments: [ProgressionAdjustment]
    ) -> String {
        guard allCompleted else {
            return "Completaste parte de la sesión. Mantendremos las cargas la próxima semana para consolidar la técnica y el volumen con seguridad."
        }
        
        switch effort {
        case .easy:
            let topExercise = adjustments.first { $0.isPositive }?.exerciseName ?? "tus ejercicios clave"
            return "Has entrenado con gran soltura y ritmo. La próxima semana subimos la sobrecarga en \(topExercise) para seguir estimulando adaptaciones."
        case .justRight:
            return "Excelente intensidad en el punto dulce de estímulo (RIR 1-2). Ajustamos una progresión moderada y segura para la siguiente semana."
        case .hard:
            return "Sesión muy exigente cerca del límite de fatiga. Mantendremos los mismos pesos la próxima semana para consolidar la técnica sin sobreentrenar."
        }
    }
    
    /// Aplica las progresiones al plan activo, actualizando los `targetKilos` y `targetReps` de las series correspondientes para la siguiente semana.
    static func applyProgressions(
        to plan: WorkoutPlan,
        workoutId: String,
        adjustments: [ProgressionAdjustment]
    ) -> WorkoutPlan {
        var updatedPlan = plan
        guard let dayIndex = updatedPlan.days.firstIndex(where: { $0.id == workoutId }) else {
            return plan
        }
        
        var updatedExercises = updatedPlan.days[dayIndex].exercises
        for adj in adjustments {
            guard let exIndex = updatedExercises.firstIndex(where: { $0.name == adj.exerciseName || $0.id == adj.exerciseId }) else {
                continue
            }
            var ex = updatedExercises[exIndex]
            
            // Actualizar el valor de texto resumen
            if ex.isTimed {
                ex.targetValueText = "Corporal"
                ex.summary = "\(ex.sets.count) series · \(adj.nextReps) s"
            } else if ex.isBodyweight {
                ex.targetValueText = "Corporal"
                ex.summary = "\(ex.sets.count) series · \(adj.nextReps) reps"
            } else {
                ex.targetValueText = "\(String(format: "%.0f", adj.nextKilos)) kg"
                ex.summary = "\(ex.sets.count) series · \(adj.nextReps) reps"
            }
            
            // Actualizar las series del ejercicio
            for sIndex in 0..<ex.sets.count {
                if !ex.isBodyweight {
                    ex.sets[sIndex].targetKilos = adj.nextKilos
                }
                ex.sets[sIndex].targetReps = adj.nextReps
                // Reiniciar para la próxima semana
                ex.sets[sIndex].isCompleted = false
                ex.sets[sIndex].actualKilos = nil
                ex.sets[sIndex].actualReps = nil
            }
            ex.isCompleted = false
            updatedExercises[exIndex] = ex
        }
        
        updatedPlan.days[dayIndex].exercises = updatedExercises
        return updatedPlan
    }
}
