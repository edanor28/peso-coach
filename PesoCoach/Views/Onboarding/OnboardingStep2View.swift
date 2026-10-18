import SwiftUI

/// Pantalla 10 · Onboarding Paso 2 (guia-diseño.md §4 Pantalla 10 y docs/design/10-onboarding-02.png).
struct OnboardingStep2View: View {
    @Binding var currentWeight: Double
    @Binding var heightCm: Int
    @Binding var age: Int
    @Binding var targetWeight: Double
    
    @State private var activeCard: Int = 0 // 0: peso, 1: altura, 2: edad, 3: meta
    @State private var editingMetric: OnboardingMetric?
    
    var onContinue: () -> Void
    var onBack: () -> Void
    
    private var estimatedWeeks: Int {
        let diff = max(0.5, currentWeight - targetWeight)
        return max(1, Int(ceil(diff / 0.5)))
    }
    
    private var coachTipText: String {
        if estimatedWeeks > 52 {
            return "Al ser una meta a largo plazo (\(estimatedWeeks) semanas), estructuraremos fases intermedias de pérdida y mantenimiento para cuidar tu metabolismo."
        } else {
            return "A 0,5 kg por semana tardarás unas \(estimatedWeeks) semanas en alcanzar tu meta con déficit moderado y sin efecto rebote."
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // Progreso
                ProgressSegments(totalSegments: 3, currentStep: 2)
                    .padding(.top, 16)
                
                Text("PASO 2 DE 3")
                    .font(.labelTag)
                    .tracking(1.0)
                    .foregroundStyle(Palette.textSecondary)
                
                // Titular
                VStack(alignment: .leading, spacing: 6) {
                    SerifHeadline(text: "¿Desde dónde *empezamos?*")
                    
                    Text("Con estos datos calibramos el volumen y la intensidad.")
                        .font(.bodyText)
                        .foregroundStyle(Palette.textSecondary)
                }
                .padding(.bottom, 6)
                
                // Rejilla 2x2 de NumberCard con soporte de tap directo en número y ajuste rápido
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        NumberCard(
                            title: "Peso actual",
                            formattedValue: String(format: "%.1f", currentWeight).replacingOccurrences(of: ".", with: ","),
                            unit: "kg",
                            isSelected: activeCard == 0,
                            onDecrement: {
                                activeCard = 0
                                currentWeight = max(30.0, currentWeight - 0.5)
                            },
                            onIncrement: {
                                activeCard = 0
                                currentWeight = min(250.0, currentWeight + 0.5)
                            },
                            onTap: { activeCard = 0 },
                            onNumberTap: {
                                activeCard = 0
                                editingMetric = .currentWeight
                            }
                        )
                        
                        NumberCard(
                            title: "Altura",
                            formattedValue: "\(heightCm)",
                            unit: "cm",
                            isSelected: activeCard == 1,
                            onDecrement: {
                                activeCard = 1
                                heightCm = max(100, heightCm - 1)
                            },
                            onIncrement: {
                                activeCard = 1
                                heightCm = min(240, heightCm + 1)
                            },
                            onTap: { activeCard = 1 },
                            onNumberTap: {
                                activeCard = 1
                                editingMetric = .height
                            }
                        )
                    }
                    
                    HStack(spacing: 12) {
                        NumberCard(
                            title: "Edad",
                            formattedValue: "\(age)",
                            unit: "años",
                            isSelected: activeCard == 2,
                            onDecrement: {
                                activeCard = 2
                                age = max(14, age - 1)
                            },
                            onIncrement: {
                                activeCard = 2
                                age = min(100, age + 1)
                            },
                            onTap: { activeCard = 2 },
                            onNumberTap: {
                                activeCard = 2
                                editingMetric = .age
                            }
                        )
                        
                        NumberCard(
                            title: "Peso objetivo",
                            formattedValue: String(format: "%.1f", targetWeight).replacingOccurrences(of: ".", with: ","),
                            unit: "kg",
                            isSelected: activeCard == 3,
                            onDecrement: {
                                activeCard = 3
                                targetWeight = max(30.0, targetWeight - 0.5)
                            },
                            onIncrement: {
                                activeCard = 3
                                targetWeight = min(250.0, targetWeight + 0.5)
                            },
                            onTap: { activeCard = 3 },
                            onNumberTap: {
                                activeCard = 3
                                editingMetric = .targetWeight
                            }
                        )
                    }
                }
                
                // CoachTip con cálculo de ritmo saludable
                CoachTip(tip: coachTipText)
                .padding(.top, 4)
                
                // Botones de acción
                VStack(spacing: 12) {
                    Button("Continuar →") {
                        onContinue()
                    }
                    .buttonStyle(.primaryButton)
                    
                    Button("Atrás") {
                        onBack()
                    }
                    .buttonStyle(.secondaryButton)
                }
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
        }
        .scrollIndicators(.hidden)
        .sheet(item: $editingMetric) { metric in
            DirectNumberInputSheet(
                metric: metric,
                initialValue: initialStringValue(for: metric),
                onSave: { newValue in
                    saveValue(newValue, for: metric)
                },
                onDismiss: {
                    editingMetric = nil
                }
            )
            .presentationDetents([.height(260)])
            .presentationDragIndicator(.visible)
        }
    }
    
    private func initialStringValue(for metric: OnboardingMetric) -> String {
        switch metric {
        case .currentWeight:
            return String(format: "%.1f", currentWeight).replacingOccurrences(of: ".", with: ",")
        case .height:
            return "\(heightCm)"
        case .age:
            return "\(age)"
        case .targetWeight:
            return String(format: "%.1f", targetWeight).replacingOccurrences(of: ".", with: ",")
        }
    }
    
    private func saveValue(_ val: Double, for metric: OnboardingMetric) {
        switch metric {
        case .currentWeight:
            currentWeight = max(30.0, min(250.0, val))
        case .height:
            heightCm = Int(max(100.0, min(240.0, val)))
        case .age:
            age = Int(max(14.0, min(100.0, val)))
        case .targetWeight:
            targetWeight = max(30.0, min(250.0, val))
        }
    }
}

enum OnboardingMetric: String, Identifiable {
    case currentWeight
    case height
    case age
    case targetWeight
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .currentWeight: return "Peso actual"
        case .height: return "Altura"
        case .age: return "Edad"
        case .targetWeight: return "Peso objetivo"
        }
    }
    
    var unit: String {
        switch self {
        case .currentWeight, .targetWeight: return "kg"
        case .height: return "cm"
        case .age: return "años"
        }
    }
    
    var isDecimal: Bool {
        switch self {
        case .currentWeight, .targetWeight: return true
        case .height, .age: return false
        }
    }
}

private struct DirectNumberInputSheet: View {
    let metric: OnboardingMetric
    let initialValue: String
    var onSave: (Double) -> Void
    var onDismiss: () -> Void
    
    @State private var text: String = ""
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                Text("EDITAR \(metric.title.uppercased())")
                    .font(.labelTag)
                    .tracking(0.8)
                    .foregroundStyle(Palette.textSecondary)
                
                Spacer()
                
                Button {
                    onDismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(Palette.textTertiary)
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 20)
            
            // Large Input field
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                TextField("", text: $text)
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(Palette.paper)
                    .keyboardType(metric.isDecimal ? .decimalPad : .numberPad)
                    .focused($isFocused)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity)
                
                Text(metric.unit)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Palette.textSecondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Palette.matte, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Palette.red.opacity(0.8), lineWidth: 1.5)
            }
            
            // Action button
            Button("Aceptar") {
                let clean = text.replacingOccurrences(of: ",", with: ".")
                if let val = Double(clean), val > 0 {
                    onSave(val)
                }
                onDismiss()
            }
            .buttonStyle(.primaryButton)
            
            Spacer()
        }
        .padding(.horizontal, 24)
        .background(Palette.ink.ignoresSafeArea())
        .onAppear {
            text = initialValue
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isFocused = true
            }
        }
    }
}

#Preview {
    ZStack {
        AmbientBackground()
        OnboardingStep2View(
            currentWeight: .constant(78.4),
            heightCm: .constant(178),
            age: .constant(32),
            targetWeight: .constant(73.0),
            onContinue: {},
            onBack: {}
        )
        .padding(.horizontal, 20)
    }
}
