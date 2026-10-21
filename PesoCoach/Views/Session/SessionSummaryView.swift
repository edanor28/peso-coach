import SwiftUI

/// Pantalla 13 · Resumen de fin de sesión (docs/design/13-resumen-sesion.jpg).
/// Muestra las métricas completadas (minutos, series, ejercicios), evolución reactiva por ejercicio
/// según el esfuerzo percibido (Fácil, Justo, Duro) con motor de sobrecarga adaptativa (Propuesta Subagente 3).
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
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                // Subtítulo con nombre del entreno y día
                Text("\(record.workoutTitle) · \(formattedDate())")
                    .font(.captionText)
                    .foregroundStyle(Palette.textSecondary)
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
                
                // Tarjeta Hero en Cristal con 3 columnas estadísticas
                HStack(spacing: 0) {
                    statColumn(value: "\(record.formattedDurationMinutes)", label: "minutos")
                    divider
                    statColumn(value: "\(record.completedSetsCount)", label: "series")
                    divider
                    statColumn(value: "\(record.completedExercisesCount)", label: "ejercicios")
                }
                .glassCard(cornerRadius: 28, padding: 20)
                
                // Sección CÓMO HA IDO (Reactiva a la sobrecarga progresiva adaptativa)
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
                
                // Tarjeta de consejo del Coach (Actualizada reactivamente según esfuerzo)
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Palette.blush)
                        Text("TU COACH")
                            .font(.system(size: 11, weight: .bold))
                            .tracking(0.8)
                            .foregroundStyle(Palette.blush)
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
                        .fill(Palette.burgundy.opacity(0.35))
                        .overlay {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .strokeBorder(Palette.red.opacity(0.28), lineWidth: 1)
                        }
                }
                
                // Sección ¿CÓMO TE HAS SENTIDO?
                VStack(alignment: .leading, spacing: 12) {
                    Text("¿CÓMO TE HAS SENTIDO?")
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
                                            .fill(isSelected ? Palette.matte : Color.white.opacity(0.06))
                                            .overlay {
                                                if isSelected {
                                                    Capsule()
                                                        .strokeBorder(Palette.redDeep.opacity(0.9), lineWidth: 1.5)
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
                    Text("Terminar")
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
            .fill(Color.white.opacity(0.10))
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
