import SwiftUI

/// Hoja modal de técnica y biomecánica (Coach de Técnica, Propuesta de Subagente 4).
/// Presenta los 3 puntos clave (Setup, Recorrido, Error común), músculos objetivo y cadencia recomendada.
struct ExerciseGuideSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    var exercise: Exercise
    
    private var guide: ExerciseTechnicalGuide {
        exercise.resolvedGuide
    }
    
    private var exerciseIconName: String {
        let lower = exercise.name.lowercased()
        if lower.contains("sentadilla") || lower.contains("squat") {
            return "figure.strengthtraining.traditional"
        } else if lower.contains("zancada") || lower.contains("lunge") {
            return "figure.cross.training"
        } else if lower.contains("peso muerto") || lower.contains("deadlift") {
            return "figure.core.training"
        } else if lower.contains("plancha") {
            return "figure.core.training"
        } else if lower.contains("flexion") || lower.contains("push") {
            return "figure.strengthtraining.traditional"
        } else if lower.contains("militar") || lower.contains("hombro") {
            return "figure.arms.open"
        } else if lower.contains("remo") || lower.contains("curl") {
            return "dumbbell.fill"
        } else {
            return "figure.mixed.cardio"
        }
    }
    
    var body: some View {
        ZStack {
            AmbientBackground(
                topSpotOffset: CGSize(width: -80, height: -220),
                bottomSpotOffset: CGSize(width: 80, height: 200)
            )
            
            VStack(spacing: 0) {
                // Barra superior de cierre accesible (44x44 pt)
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("GUÍA TÉCNICA DEL COACH")
                            .font(.labelTag)
                            .tracking(0.8)
                            .foregroundStyle(Palette.redText)
                    }
                    
                    Spacer()
                    
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(Palette.paper)
                            .frame(width: 44, height: 44)
                            .background(Color.white.opacity(0.08), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Cerrar guía técnica")
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 8)
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Titular con Instrument Serif
                        VStack(alignment: .leading, spacing: 4) {
                            SerifHeadline(text: "\(exercise.name.components(separatedBy: " ").first ?? "") *\(exercise.name.components(separatedBy: " ").dropFirst().joined(separator: " "))*")
                            
                            Text(exercise.targetValueText.lowercased().contains("corporal") ? "Peso corporal" : "Con mancuernas")
                                .font(.captionText)
                                .foregroundStyle(Palette.textSecondary)
                        }
                        .padding(.top, 4)
                        
                        // Tarjeta Hero en Cristal con Icono y Músculos Diana
                        VStack(spacing: 14) {
                            HStack(spacing: 16) {
                                ZStack {
                                    Circle()
                                        .fill(Palette.burgundy.opacity(0.6))
                                        .frame(width: 64, height: 64)
                                    
                                    Image(systemName: exerciseIconName)
                                        .font(.system(size: 28, weight: .medium))
                                        .foregroundStyle(Palette.paper)
                                }
                                
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("MÚSCULOS DIANA")
                                        .font(.system(size: 11, weight: .bold))
                                        .tracking(0.8)
                                        .foregroundStyle(Palette.blush)
                                    
                                    // Chips primarios y secundarios
                                    FlowChipsView(
                                        primary: guide.primaryMuscles,
                                        secondary: guide.secondaryMuscles
                                    )
                                }
                            }
                            
                            MatteDivider()
                            
                            // Cadencia de tempo recomendada
                            HStack(spacing: 8) {
                                Image(systemName: "metronome.fill")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(Palette.redText)
                                
                                Text("Cadencia de ritmo recomendada:")
                                    .font(.captionText)
                                    .foregroundStyle(Palette.textSecondary)
                                
                                Spacer()
                                
                                Text("\(guide.tempoEccentricSeconds)s bajada · \(guide.tempoIsometricSeconds)s pausa · \(guide.tempoConcentricSeconds)s subida")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(Palette.paper)
                            }
                        }
                        .glassCard(cornerRadius: 24, padding: 18)
                        
                        // Bloque de los 3 Puntos Clave
                        VStack(alignment: .leading, spacing: 12) {
                            Text("LOS 3 PUNTOS CLAVE")
                                .font(.labelTag)
                                .tracking(0.8)
                                .foregroundStyle(Palette.textSecondary)
                            
                            VStack(spacing: 0) {
                                // 1. Colocación (Setup)
                                KeyPointRow(
                                    stepNumber: "1",
                                    title: "Colocación y postura",
                                    description: guide.setupInstructions,
                                    iconName: "mappin.circle.fill",
                                    iconColor: Palette.paper
                                )
                                
                                MatteDivider()
                                
                                // 2. Recorrido y respiración
                                KeyPointRow(
                                    stepNumber: "2",
                                    title: "Recorrido y respiración",
                                    description: guide.executionCue,
                                    iconName: "arrow.up.and.down.circle.fill",
                                    iconColor: Palette.paper
                                )
                                
                                MatteDivider()
                                
                                // 3. Error común a evitar
                                KeyPointRow(
                                    stepNumber: "3",
                                    title: "Error común a evitar",
                                    description: guide.commonMistake,
                                    iconName: "xmark.circle.fill",
                                    iconColor: Palette.redText,
                                    isWarning: true
                                )
                            }
                            .matteCard(cornerRadius: 20, padding: 0)
                        }
                        
                        // Botón primario Entendido
                        Button("Entendido") {
                            dismiss()
                        }
                        .buttonStyle(.primaryButton)
                        .padding(.top, 8)
                        .padding(.bottom, 24)
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

/// Fila estructurada para cada uno de los 3 puntos clave
private struct KeyPointRow: View {
    var stepNumber: String
    var title: String
    var description: String
    var iconName: String
    var iconColor: Color
    var isWarning: Bool = false
    
    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: iconName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(iconColor)
                .frame(width: 24, height: 24)
                .padding(.top, 2)
            
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(isWarning ? Palette.redText : Palette.paper)
                }
                
                Text(description)
                    .font(.bodyText)
                    .foregroundStyle(isWarning ? Palette.paper.opacity(0.9) : Palette.textSecondary)
                    .lineSpacing(3)
            }
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

/// Componente que dibuja los chips de músculos de forma fluida
private struct FlowChipsView: View {
    var primary: [String]
    var secondary: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                ForEach(primary, id: \.self) { muscle in
                    Text(muscle)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Palette.paper)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(Palette.redDeep.opacity(0.7), in: Capsule())
                }
            }
            
            if !secondary.isEmpty {
                HStack(spacing: 6) {
                    ForEach(secondary, id: \.self) { muscle in
                        Text(muscle)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Palette.textSecondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.white.opacity(0.06), in: Capsule())
                    }
                }
            }
        }
    }
}

#Preview {
    ExerciseGuideSheet(
        exercise: WorkoutPlan.mockWeekPlan.days[0].exercises[0]
    )
}
