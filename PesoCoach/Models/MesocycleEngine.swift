import Foundation

/// Fases biomecánicas del mesociclo de 4 semanas (Sobrecarga progresiva y desentrenamiento planificado).
enum MesocyclePhase: String, CaseIterable, Identifiable {
    case calibration = "Calibración"
    case volume = "+Volumen"
    case intensity = "+Intensidad"
    case deload = "Descarga Activa"
    
    var id: String { rawValue }
    
    var weekNumber: Int {
        switch self {
        case .calibration: return 1
        case .volume: return 2
        case .intensity: return 3
        case .deload: return 4
        }
    }
    
    var badgeText: String {
        switch self {
        case .calibration: return "Calibración"
        case .volume: return "+Volumen"
        case .intensity: return "+Intensidad"
        case .deload: return "Descarga Activa"
        }
    }
    
    var subtitle: String {
        switch self {
        case .calibration:
            return "Adaptación neuromuscular y calibración de cargas base (RIR 2-3)."
        case .volume:
            return "Sobrecarga de volumen: +1 repetición o +5 segundos por serie."
        case .intensity:
            return "Intensificación de carga (+1 a 2 kg) o tempo excéntrico controlado."
        case .deload:
            return "Descarga activa (-30% series) para supercompensación articular."
        }
    }
}

/// Motor de Mesociclo de 4 Semanas (Módulo 5 de la Arquitectura del Motor IA).
/// Periodiza una rutina generada por la IA a lo largo de 4 microciclos deterministas sin llamadas a Gemini.
struct MesocycleEngine {
    
    /// Devuelve la fase del mesociclo para un número de semana dado (1 a 4).
    static func phase(forWeek week: Int) -> MesocyclePhase {
        let normalizedWeek = max(1, min(4, ((week - 1) % 4) + 1))
        switch normalizedWeek {
        case 1: return .calibration
        case 2: return .volume
        case 3: return .intensity
        case 4: return .deload
        default: return .calibration
        }
    }
    
    /// Aplica la progresión de sobrecarga o descarga al plan base según la semana objetivo del mesociclo.
    static func applyMesocycleProgression(basePlan: WorkoutPlan, targetWeek: Int) -> WorkoutPlan {
        let normalizedWeek = max(1, min(4, ((targetWeek - 1) % 4) + 1))
        let isDeload = (normalizedWeek == 4)
        
        var progressedDays: [DailyWorkout] = []
        
        for day in basePlan.days {
            if day.status == .rest || day.exercises.isEmpty {
                progressedDays.append(day)
                continue
            }
            
            var updatedExercises: [Exercise] = []
            
            for exercise in day.exercises {
                var progressedExercise = exercise
                let isIsometric = exercise.isTimed || exercise.metricUnit == .seconds
                let isBodyweight = exercise.isBodyweight
                
                switch normalizedWeek {
                case 1:
                    // SEMANA 1: Calibración técnica (Series y repeticiones base)
                    progressedExercise = exercise
                    
                case 2:
                    // SEMANA 2: Sobrecarga de volumen (+1 repetición o +5 s por serie)
                    var updatedSets: [WorkoutSet] = []
                    for s in exercise.sets {
                        var updatedSet = s
                        if isIsometric {
                            let newSeconds = s.targetReps + 5
                            updatedSet.targetReps = newSeconds
                            updatedSet.actualReps = newSeconds
                        } else {
                            let newReps = s.targetReps + 1
                            updatedSet.targetReps = newReps
                            updatedSet.actualReps = newReps
                        }
                        updatedSets.append(updatedSet)
                    }
                    progressedExercise.sets = updatedSets
                    
                    // Actualizar summary
                    if let firstSet = updatedSets.first {
                        let unitString = isIsometric ? "\(firstSet.targetReps) s" : "\(firstSet.targetReps) reps"
                        progressedExercise.summary = "\(updatedSets.count) series · \(unitString)"
                    }
                    
                case 3:
                    // SEMANA 3: Intensificación (+1 a +2 kg en carga o mayor tempo excéntrico)
                    var updatedSets: [WorkoutSet] = []
                    let kiloIncrement: Double = {
                        let lower = exercise.name.lowercased()
                        if lower.contains("sentadilla") || lower.contains("squat") ||
                           lower.contains("peso muerto") || lower.contains("deadlift") ||
                           lower.contains("press") || lower.contains("remo") {
                            return 2.0
                        }
                        return 1.0
                    }()
                    
                    for s in exercise.sets {
                        var updatedSet = s
                        if !isBodyweight && s.targetKilos > 0 {
                            let newKilos = s.targetKilos + kiloIncrement
                            updatedSet.targetKilos = newKilos
                            updatedSet.actualKilos = newKilos
                        }
                        // Mantener las reps de la semana 2
                        if isIsometric {
                            let newSeconds = s.targetReps + 5
                            updatedSet.targetReps = newSeconds
                            updatedSet.actualReps = newSeconds
                        } else {
                            let newReps = s.targetReps + 1
                            updatedSet.targetReps = newReps
                            updatedSet.actualReps = newReps
                        }
                        updatedSets.append(updatedSet)
                    }
                    progressedExercise.sets = updatedSets
                    
                    if !isBodyweight, let firstSet = updatedSets.first, firstSet.targetKilos > 0 {
                        progressedExercise.targetValueText = String(format: "%.0f kg", firstSet.targetKilos)
                    } else if isBodyweight {
                        // En peso corporal, intensificación mediante tempo excéntrico más lento (3s)
                        if var guide = progressedExercise.technicalGuide {
                            guide.tempoEccentricSeconds = max(3, guide.tempoEccentricSeconds + 1)
                            progressedExercise.technicalGuide = guide
                        }
                        progressedExercise.coachTip = "Semana 3: Desciende en 3 segundos controlados para máxima tensión mecánica."
                    }
                    
                    if let firstSet = updatedSets.first {
                        let unitString = isIsometric ? "\(firstSet.targetReps) s" : "\(firstSet.targetReps) reps"
                        progressedExercise.summary = "\(updatedSets.count) series · \(unitString)"
                    }
                    
                case 4:
                    // SEMANA 4: Descarga activa (-30% de series para recuperación articular)
                    let currentCount = exercise.sets.count
                    let deloadSetCount = max(2, Int(round(Double(currentCount) * 0.70)))
                    let slicedSets = Array(exercise.sets.prefix(deloadSetCount))
                    
                    var reindexedSets: [WorkoutSet] = []
                    for (idx, s) in slicedSets.enumerated() {
                        var reindexed = s
                        reindexed.setNumber = idx + 1
                        reindexedSets.append(reindexed)
                    }
                    progressedExercise.sets = reindexedSets
                    
                    if let firstSet = reindexedSets.first {
                        let unitString = isIsometric ? "\(firstSet.targetReps) s" : "\(firstSet.targetReps) reps"
                        progressedExercise.summary = "\(reindexedSets.count) series · \(unitString)"
                    }
                    progressedExercise.coachTip = "Descarga activa: Volumen reducido un 30% para regeneración articular y del sistema nervioso."
                    
                default:
                    break
                }
                
                updatedExercises.append(progressedExercise)
            }
            
            // Recalcular minutos y calorías del día según el volumen del microciclo
            var updatedDay = day
            updatedDay.exercises = updatedExercises
            
            if isDeload {
                updatedDay.targetMinutes = max(15, Int(round(Double(day.targetMinutes) * 0.75)))
                updatedDay.targetCalories = max(100, Int(round(Double(day.targetCalories) * 0.75)))
            } else if normalizedWeek == 2 || normalizedWeek == 3 {
                updatedDay.targetMinutes = Int(round(Double(day.targetMinutes) * 1.05))
                updatedDay.targetCalories = Int(round(Double(day.targetCalories) * 1.05))
            }
            
            progressedDays.append(updatedDay)
        }
        
        let phase = phase(forWeek: normalizedWeek)
        let updatedTitle = "Semana \(normalizedWeek) de 4 · \(phase.rawValue)"
        
        return WorkoutPlan(
            id: basePlan.id,
            title: updatedTitle,
            weekNumber: normalizedWeek,
            days: progressedDays,
            createdAt: basePlan.createdAt,
            mesocycleWeek: normalizedWeek,
            isDeloadWeek: isDeload
        )
    }
}

