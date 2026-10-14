import SwiftUI

/// Pantalla 13 · Resumen de fin de sesión (docs/design/13-resumen-sesion.jpg).
/// Muestra las métricas completadas (minutos, series, ejercicios), evolución por ejercicio,
/// recomendación del coach y selector de esfuerzo percibido (Fácil, Justo, Duro).
struct SessionSummaryView: View {
    var record: WorkoutSessionRecord
    var onFinish: (PerceivedEffort) -> Void
    
    @State private var selectedEffort: PerceivedEffort = .justRight
    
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
                
                // Tarjeta Hero en Cristal con 3 columnas estadísticas
                HStack(spacing: 0) {
                    statColumn(value: "\(record.formattedDurationMinutes)", label: "minutos")
                    divider
                    statColumn(value: "\(record.completedSetsCount)", label: "series")
                    divider
                    statColumn(value: "\(record.completedExercisesCount)", label: "ejercicios")
                }
                .glassCard(cornerRadius: 28, padding: 20)
                
                // Sección CÓMO HA IDO
                VStack(alignment: .leading, spacing: 10) {
                    Text("CÓMO HA IDO")
                        .font(.labelTag)
                        .tracking(0.8)
                        .foregroundStyle(Palette.textSecondary)
                    
                    VStack(spacing: 0) {
                        ForEach(Array(record.exerciseSummaries.enumerated()), id: \.element.id) { index, item in
                            HStack {
                                Text(item.exerciseName)
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundStyle(Palette.paper)
                                
                                Spacer()
                                
                                Text(item.progressionText)
                                    .font(.system(size: 15, weight: item.isPositive ? .semibold : .medium))
                                    .foregroundStyle(item.isPositive ? Palette.redText : Palette.textSecondary)
                            }
                            .padding(.vertical, 12)
                            .padding(.horizontal, 14)
                            
                            if index < record.exerciseSummaries.count - 1 {
                                MatteDivider()
                            }
                        }
                    }
                    .matteCard(cornerRadius: 22, padding: 0)
                }
                
                // Tarjeta de consejo del Coach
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
                    
                    Text(record.coachFeedback)
                        .font(.bodyText)
                        .foregroundStyle(Palette.paper)
                        .lineSpacing(3)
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
                                selectedEffort = effort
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
            onFinish: { _ in }
        )
    }
}

