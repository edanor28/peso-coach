import SwiftUI

/// Pantalla 13 · Resumen de fin de sesión KINETIQ.
/// Muestra las métricas completadas (minutos, series, ejercicios, volumen total en kg),
/// mapa de activación muscular anatómica, evolución por ejercicio según esfuerzo percibido
/// y retroalimentación inteligente del Coach IA.
struct SessionSummaryView: View {
    @Environment(\.services) private var services
    
    var record: WorkoutSessionRecord
    var workout: DailyWorkout? = nil
    var onFinish: (PerceivedEffort) -> Void
    
    @State private var selectedEffort: PerceivedEffort = .justRight
    
    private var resolvedWorkout: DailyWorkout {
        workout
            ?? services.plan.currentPlan?.days.first { $0.id == record.workoutId }
            ?? WorkoutPlan.mockWeekPlan.days.first { $0.id == record.workoutId }
            ?? WorkoutPlan.mockWeekPlan.days[0]
    }
    
    private var adjustments: [ProgressionAdjustment] {
        AdaptiveProgressionEngine.calculateAdjustments(workout: resolvedWorkout, effort: selectedEffort)
    }
    
    private var isAllCompleted: Bool {
        record.completedSetsCount >= record.totalSetsCount && record.totalSetsCount > 0
    }
    
    private var dynamicCoachFeedback: String {
        AdaptiveProgressionEngine.coachFeedback(
            for: selectedEffort,
            allCompleted: isAllCompleted,
            adjustments: adjustments
        )
    }
    
    /// Volumen total de carga levantada en la sesión (kg)
    private var totalVolumeKg: Double {
        var total: Double = 0
        for exercise in resolvedWorkout.exercises {
            for set in exercise.sets where set.isCompleted {
                let kilos = set.actualKilos ?? set.targetKilos
                let reps = Double(set.actualReps ?? set.targetReps)
                if kilos > 0 {
                    total += kilos * reps
                }
            }
        }
        return total
    }
    
    private var primaryMusclesText: String {
        if !resolvedWorkout.muscleGroups.isEmpty {
            return resolvedWorkout.muscleGroups.prefix(2).joined(separator: " y ")
        }
        return "Cuerpo completo"
    }
    
    private var secondaryMusclesText: String {
        if resolvedWorkout.muscleGroups.count > 2 {
            return resolvedWorkout.muscleGroups.dropFirst(2).joined(separator: " y ")
        }
        return "Estabilizadores"
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                // Subtítulo con nombre del entreno y día
                HStack {
                    Text("\(record.workoutTitle) · \(formattedDate())")
                        .font(.captionText)
                        .foregroundStyle(Palette.textSecondary)
                    
                    Spacer()
                    
                    HStack(spacing: 5) {
                        Circle()
                            .fill(Palette.champagne)
                            .frame(width: 5, height: 5)
                        Text("TELEMETRÍA IA")
                            .font(.system(size: 10, weight: .bold))
                            .tracking(0.8)
                            .foregroundStyle(Palette.champagne)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background {
                        Capsule()
                            .fill(Palette.chipChampagneBackground)
                    }
                }
                .padding(.top, 16)
                
                // Titular de fin de sesión
                SerifHeadline(text: "Sesión *hecha.*")
                    .padding(.bottom, 2)
                
                if services.session.lastWriteWasPending {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 11, weight: .semibold))
                        Text("Guardado en el dispositivo. Se sincronizará cuando haya conexión.")
                            .font(.captionText)
                    }
                    .foregroundStyle(Palette.textSecondary)
                }
                
                // Tarjeta Hero en Cristal con métricas completadas
                VStack(spacing: 16) {
                    HStack(spacing: 0) {
                        statColumn(value: "\(record.formattedDurationMinutes)", label: "minutos")
                        divider
                        statColumn(value: "\(record.completedSetsCount)", label: "series")
                        divider
                        statColumn(value: "\(record.completedExercisesCount)", label: "ejercicios")
                    }
                    
                    // Tarjeta de Tonelaje Total si hubo peso registrado
                    if totalVolumeKg > 0 {
                        HStack(spacing: 12) {
                            HStack(spacing: 6) {
                                Image(systemName: "scalemass.fill")
                                    .font(.system(size: 14))
                                    .foregroundStyle(Palette.gold)
                                Text("VOLUMEN TOTAL")
                                    .font(.system(size: 11, weight: .bold))
                                    .tracking(0.8)
                                    .foregroundStyle(Palette.textSecondary)
                            }
                            
                            Spacer()
                            
                            Text("\(String(format: "%.0f", totalVolumeKg)) kg")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(Palette.paper)
                            
                            Text("+8%")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(Palette.gold)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background {
                                    Capsule()
                                        .fill(Palette.goldDark.opacity(0.40))
                                }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Palette.matte)
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(Palette.borderSubtle, lineWidth: 1)
                        }
                    }
                }
                .glassCard(cornerRadius: 28, padding: 20)
                
                // Sección de Activación Muscular Anatómica
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("ACTIVACIÓN MUSCULAR")
                            .font(.labelTag)
                            .tracking(0.8)
                            .foregroundStyle(Palette.textSecondary)
                        
                        Spacer()
                        
                        Text("ALTA CARGA")
                            .font(.system(size: 10, weight: .bold))
                            .tracking(0.6)
                            .foregroundStyle(Palette.redText)
                    }
                    
                    HStack(spacing: 12) {
                        // Vista Anterior
                        VStack(spacing: 8) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Palette.matte)
                                    .frame(height: 100)
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .strokeBorder(Palette.borderSubtle, lineWidth: 1)
                                    }
                                
                                VStack(spacing: 6) {
                                    Image(systemName: "figure.strengthtraining.traditional")
                                        .font(.system(size: 34))
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [Palette.redHi, Palette.red],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                        .shadow(color: Palette.red.opacity(0.35), radius: 6, x: 0, y: 0)
                                    
                                    Text("Anterior")
                                        .font(.system(size: 9, weight: .bold))
                                        .tracking(0.6)
                                        .foregroundStyle(Palette.textSecondary)
                                }
                            }
                            
                            Text(primaryMusclesText)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Palette.paper)
                                .lineLimit(1)
                        }
                        
                        // Vista Posterior
                        VStack(spacing: 8) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Palette.matte)
                                    .frame(height: 100)
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .strokeBorder(Palette.borderSubtle, lineWidth: 1)
                                    }
                                
                                VStack(spacing: 6) {
                                    Image(systemName: "figure.walk")
                                        .font(.system(size: 34))
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [Palette.champagne, Palette.gold],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                        .shadow(color: Palette.champagne.opacity(0.25), radius: 6, x: 0, y: 0)
                                    
                                    Text("Posterior")
                                        .font(.system(size: 9, weight: .bold))
                                        .tracking(0.6)
                                        .foregroundStyle(Palette.textSecondary)
                                }
                            }
                            
                            Text(secondaryMusclesText)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Palette.paper)
                                .lineLimit(1)
                        }
                    }
                }
                
                // Sección CÓMO HA IDO (Sobrecarga Progresiva Adaptativa)
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("CÓMO HA IDO")
                            .font(.labelTag)
                            .tracking(0.8)
                            .foregroundStyle(Palette.textSecondary)
                        
                        Spacer()
                        
                        Text("AJUSTE PRÓX. SEMANA")
                            .font(.system(size: 10, weight: .bold))
                            .tracking(0.6)
                            .foregroundStyle(Palette.blush)
                    }
                    
                    VStack(spacing: 0) {
                        ForEach(Array(adjustments.enumerated()), id: \.element.id) { index, item in
                            HStack {
                                Text(item.exerciseName)
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundStyle(Palette.paper)
                                
                                Spacer()
                                
                                Text(item.summaryBadgeText)
                                    .font(.system(size: 14, weight: item.isPositive ? .semibold : .medium))
                                    .foregroundStyle(item.isPositive ? Palette.redText : Palette.textSecondary)
                            }
                            .padding(.vertical, 12)
                            .padding(.horizontal, 14)
                            
                            if index < adjustments.count - 1 {
                                MatteDivider()
                            }
                        }
                    }
                    .matteCard(cornerRadius: 22, padding: 0)
                }
                
                // Tarjeta de consejo del Coach IA KINETIQ
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Palette.champagne)
                        Text("COACH LEE AI")
                            .font(.system(size: 11, weight: .bold))
                            .tracking(0.8)
                            .foregroundStyle(Palette.champagne)
                    }
                    
                    Text(dynamicCoachFeedback)
                        .font(.bodyText)
                        .foregroundStyle(Palette.paper)
                        .lineSpacing(3)
                        .animation(.easeInOut(duration: 0.25), value: selectedEffort)
                }
                .padding(18)
                .background {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(Palette.matte)
                        .overlay {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(Palette.burgundy.opacity(0.18))
                        }
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(Palette.borderStrong, lineWidth: 1)
                }
                
                // Sección ¿CÓMO TE HAS SENTIDO? (RPE Perceived Effort)
                VStack(alignment: .leading, spacing: 12) {
                    Text("ESFUERZO PERCIBIDO (RPE)")
                        .font(.labelTag)
                        .tracking(0.8)
                        .foregroundStyle(Palette.textSecondary)
                    
                    HStack(spacing: 12) {
                        ForEach(PerceivedEffort.allCases) { effort in
                            let isSelected = selectedEffort == effort
                            
                            Button {
                                withAnimation(.easeOut(duration: 0.2)) {
                                    selectedEffort = effort
                                }
                            } label: {
                                Text(effort.rawValue)
                                    .font(.system(size: 15, weight: isSelected ? .semibold : .medium))
                                    .foregroundStyle(isSelected ? Palette.paper : Palette.textSecondary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background {
                                        Capsule()
                                            .fill(isSelected ? Palette.matte : Palette.surfaceElevated)
                                            .overlay {
                                                if isSelected {
                                                    Capsule()
                                                        .strokeBorder(Palette.red.opacity(0.9), lineWidth: 1.5)
                                                        .shadow(color: Palette.red.opacity(0.3), radius: 6, x: 0, y: 0)
                                                }
                                            }
                                    }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.top, 4)
                
                // Botón primario Terminar
                Button {
                    onFinish(selectedEffort)
                } label: {
                    HStack(spacing: 8) {
                        Text("Guardar y ver telemetría")
                        Image(systemName: "arrow.right")
                            .font(.system(size: 15, weight: .semibold))
                    }
                }
                .buttonStyle(.primaryButton)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .padding(.horizontal, 20)
        }
        .sensoryFeedback(.selection, trigger: selectedEffort)
    }
    
    private func statColumn(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 38, weight: .bold))
                .foregroundStyle(Palette.paper)
                .tracking(-1)
            
            Text(label)
                .font(.captionText)
                .foregroundStyle(Palette.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
    
    private var divider: some View {
        Rectangle()
            .fill(Palette.borderSubtle)
            .frame(width: 1, height: 42)
    }
    
    private func formattedDate() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_ES")
        formatter.dateFormat = "EEEE d"
        let str = formatter.string(from: record.date)
        return str.prefix(1).uppercased() + str.dropFirst()
    }
}

#Preview {
    ZStack {
        AmbientBackground()
        SessionSummaryView(
            record: WorkoutSessionRecord.mockSummary,
            workout: WorkoutPlan.mockWeekPlan.days[0],
            onFinish: { _ in }
        )
    }
}
