import SwiftUI
import UIKit

/// Hoja modal compacta para ajuste interactivo de kilos y repeticiones/tiempo
/// durante la sesión de entrenamiento activa.
/// Respeta la dirección visual "Burdeos", superficies mate sobre AmbientBackground
/// y áreas táctiles mínimas de 44x44 pt.
struct QuickSetEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    var exerciseName: String
    var setNumber: Int
    var isBodyweight: Bool
    var metricUnit: ExerciseMetricUnit
    var initialKilos: Double
    var initialReps: Int
    var onConfirm: (Double, Int) -> Void
    
    @State private var kilos: Double
    @State private var reps: Int
    
    init(
        exerciseName: String,
        setNumber: Int,
        isBodyweight: Bool = false,
        metricUnit: ExerciseMetricUnit = .reps,
        initialKilos: Double,
        initialReps: Int,
        onConfirm: @escaping (Double, Int) -> Void
    ) {
        self.exerciseName = exerciseName
        self.setNumber = setNumber
        self.isBodyweight = isBodyweight
        self.metricUnit = metricUnit
        self.initialKilos = initialKilos
        self.initialReps = initialReps
        self.onConfirm = onConfirm
        _kilos = State(initialValue: initialKilos)
        _reps = State(initialValue: initialReps)
    }
    
    private var formattedKilos: String {
        if kilos.truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.0f", kilos)
        } else {
            return String(format: "%.1f", kilos).replacingOccurrences(of: ".", with: ",")
        }
    }
    
    private var unitSuffix: String {
        switch metricUnit {
        case .seconds: return "s"
        case .repsPerSide: return "/lado"
        case .reps: return "reps"
        }
    }
    
    private var repsSectionTitle: String {
        switch metricUnit {
        case .seconds: return "TIEMPO OBJETIVO"
        case .repsPerSide: return "REPETICIONES POR LADO"
        case .reps: return "REPETICIONES"
        }
    }
    
    private var kilosDeltaText: String? {
        let diff = ((kilos - initialKilos) * 10).rounded() / 10
        guard abs(diff) >= 0.1 else { return nil }
        let sign = diff > 0 ? "+" : "−"
        let val = abs(diff)
        let formatted = val.truncatingRemainder(dividingBy: 1) == 0
            ? String(format: "%.0f", val)
            : String(format: "%.1f", val).replacingOccurrences(of: ".", with: ",")
        return "\(sign)\(formatted) kg"
    }
    
    private var repsDeltaText: String? {
        let diff = reps - initialReps
        guard diff != 0 else { return nil }
        let sign = diff > 0 ? "+" : "−"
        return "\(sign)\(abs(diff)) \(unitSuffix)"
    }
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Barra superior de cierre y contexto
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("AJUSTE RÁPIDO · SERIE \(setNumber)")
                            .font(.labelTag)
                            .tracking(0.8)
                            .foregroundStyle(Palette.redText)
                        
                        Text(exerciseName.isEmpty ? "Serie \(setNumber)" : exerciseName)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Palette.paper)
                            .lineLimit(1)
                    }
                    
                    Spacer()
                    
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Palette.paper)
                            .frame(width: 44, height: 44)
                            .background(Color.white.opacity(0.08), in: Circle())
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Cerrar ajuste de serie")
                }
                .padding(.top, 4)
                
                // Sección de Kilos (solo si no es ejercicio corporal)
                if !isBodyweight {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("PESO / CARGA")
                                .font(.labelTag)
                                .tracking(0.8)
                                .foregroundStyle(Palette.textSecondary)
                            
                            Spacer()
                            
                            if let delta = kilosDeltaText {
                                Text(delta)
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(Palette.redText)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Palette.red.opacity(0.18), in: Capsule())
                            }
                        }
                        
                        // Cifra grande de kilos
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text(formattedKilos)
                                .font(.system(size: 40, weight: .bold).monospacedDigit())
                                .foregroundStyle(Palette.paper)
                            
                            Text("kg")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(Palette.textSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 4)
                        
                        // Botones de ajuste de kilos (-2.5, -1, +1, +2.5)
                        HStack(spacing: 8) {
                            QuickStepButton(title: "−2.5 kg") {
                                adjustKilos(by: -2.5)
                            }
                            QuickStepButton(title: "−1 kg") {
                                adjustKilos(by: -1.0)
                            }
                            QuickStepButton(title: "+1 kg") {
                                adjustKilos(by: 1.0)
                            }
                            QuickStepButton(title: "+2.5 kg") {
                                adjustKilos(by: 2.5)
                            }
                        }
                        
                        // Ajuste fino (±0.5 kg)
                        HStack(spacing: 8) {
                            QuickStepButton(title: "−0.5 kg (fino)", isFine: true) {
                                adjustKilos(by: -0.5)
                            }
                            QuickStepButton(title: "+0.5 kg (fino)", isFine: true) {
                                adjustKilos(by: 0.5)
                            }
                        }
                    }
                    .matteCard(cornerRadius: 18, padding: 14)
                }
                
                // Sección de Repeticiones / Segundos
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(repsSectionTitle)
                            .font(.labelTag)
                            .tracking(0.8)
                            .foregroundStyle(Palette.textSecondary)
                        
                        Spacer()
                        
                        if let delta = repsDeltaText {
                            Text(delta)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Palette.redText)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Palette.red.opacity(0.18), in: Capsule())
                        }
                    }
                    
                    // Cifra grande de repeticiones / tiempo
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text("\(reps)")
                            .font(.system(size: 40, weight: .bold).monospacedDigit())
                            .foregroundStyle(Palette.paper)
                        
                        Text(unitSuffix)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(Palette.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 4)
                    
                    // Botones de ajuste de repeticiones (-5, -1, +1, +5)
                    HStack(spacing: 8) {
                        QuickStepButton(title: "−5") {
                            adjustReps(by: -5)
                        }
                        QuickStepButton(title: "−1") {
                            adjustReps(by: -1)
                        }
                        QuickStepButton(title: "+1") {
                            adjustReps(by: 1)
                        }
                        QuickStepButton(title: "+5") {
                            adjustReps(by: 5)
                        }
                    }
                }
                .matteCard(cornerRadius: 18, padding: 14)
                
                // Botón primario de confirmación
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    onConfirm(kilos, reps)
                    dismiss()
                } label: {
                    Text("Confirmar ajuste")
                }
                .buttonStyle(.primaryButton)
                .padding(.top, 4)
                .padding(.bottom, 20)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
        }
        .background {
            ZStack {
                Palette.ink.ignoresSafeArea()
                AmbientBackground(
                    topSpotOffset: CGSize(width: -80, height: -180),
                    bottomSpotOffset: CGSize(width: 80, height: 160)
                )
            }
        }
        .presentationDetents(isBodyweight ? [.height(360)] : [.height(540), .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(32)
    }
    
    private func adjustKilos(by delta: Double) {
        let rounded = ((kilos + delta) * 10).rounded() / 10
        kilos = max(0.0, min(300.0, rounded))
    }
    
    private func adjustReps(by delta: Int) {
        let newReps = reps + delta
        reps = max(1, min(600, newReps))
    }
}

/// Botón con microajuste de paso rápido y área táctil accesible >= 44 pt
private struct QuickStepButton: View {
    let title: String
    var isFine: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
        }) {
            Text(title)
                .font(.system(size: isFine ? 13 : 14, weight: .semibold))
                .foregroundStyle(isFine ? Palette.textSecondary : Palette.paper)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(isFine ? Color.white.opacity(0.04) : Color.white.opacity(0.08))
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Color.white.opacity(isFine ? 0.08 : 0.14), lineWidth: 1)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview("Con kilos") {
    QuickSetEditSheet(
        exerciseName: "Sentadilla búlgara",
        setNumber: 2,
        isBodyweight: false,
        metricUnit: .reps,
        initialKilos: 14.0,
        initialReps: 12,
        onConfirm: { _, _ in }
    )
}

#Preview("Corporal") {
    QuickSetEditSheet(
        exerciseName: "Plancha frontal",
        setNumber: 1,
        isBodyweight: true,
        metricUnit: .seconds,
        initialKilos: 0,
        initialReps: 45,
        onConfirm: { _, _ in }
    )
}
