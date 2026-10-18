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
    
    private var targetBMI: Double {
        let heightM = Double(heightCm) / 100.0
        guard heightM > 0 else { return 22.0 }
        return targetWeight / (heightM * heightM)
    }
    
    private var formattedTargetBMI: String {
        String(format: "%.1f", targetBMI).replacingOccurrences(of: ".", with: ",")
    }
    
    private var estimatedWeeks: Int {
        let weightDiff = currentWeight - targetWeight
        if abs(weightDiff) < 0.3 {
            return 0
        } else if weightDiff > 0 {
            // Pérdida de grasa a 0,5 kg/semana (~500 kcal/día de déficit moderado)
            return max(1, Int(ceil(weightDiff / 0.5)))
        } else {
            // Ganancia muscular a 0,25 kg/semana (+250 kcal/día de superávit controlado)
            return max(1, Int(ceil(abs(weightDiff) / 0.25)))
        }
    }
    
    private var coachTipText: String {
        let weightDiff = currentWeight - targetWeight
        
        // Escenario c: Mantenimiento y Recomposición corporal (diferencia < 0.3 kg)
        if abs(weightDiff) < 0.3 {
            if targetBMI < 18.5 {
                return "Consejo de atención médica: tu peso objetivo sitúa tu IMC en \(formattedTargetBMI), por debajo del rango saludable recomendado por la OMS (< 18,5). Te aconsejamos consultar con un profesional de la salud."
            }
            return "Tu meta es de recomposición corporal: mantener peso optimizando masa muscular y reduciendo porcentaje graso mediante sobrecarga progresiva."
        }
        
        // Escenario a: Pérdida de grasa (currentWeight > targetWeight)
        if weightDiff > 0 {
            // Seguridad / IMC
            if targetBMI < 18.5 {
                return "Consejo de atención médica: tu peso objetivo sitúa tu IMC en \(formattedTargetBMI), por debajo del rango saludable recomendado por la OMS (< 18,5). Te aconsejamos consultar con un profesional de la salud antes de buscar este peso."
            }
            
            if estimatedWeeks > 52 {
                return "Al ser una meta a largo plazo (\(estimatedWeeks) semanas), te aconsejamos estructurar fases intermedias de dieta y mantenimiento para proteger el metabolismo basal."
            } else {
                let weeksText = estimatedWeeks == 1 ? "1 semana" : "unas \(estimatedWeeks) semanas"
                return "A 0,5 kg por semana tardarás \(weeksText) en alcanzar tu meta con déficit moderado y sin efecto rebote."
            }
        }
        
        // Escenario b: Ganancia muscular / Superávit controlado (currentWeight < targetWeight)
        let weeksText = estimatedWeeks == 1 ? "1 semana" : "unas \(estimatedWeeks) semanas"
        return "Para ganar masa muscular limpia con superávit calórico controlado (+250 kcal/día), tardarás \(weeksText)."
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
                
                // CoachTip con cálculo de ritmo saludable en tiempo real
                CoachTip(tip: coachTipText)
                    .animation(.easeInOut(duration: 0.22), value: coachTipText)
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
        .sensoryFeedback(.selection, trigger: activeCard)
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

#Preview("Pérdida de grasa") {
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

#Preview("Ganancia muscular") {
    ZStack {
        AmbientBackground()
        OnboardingStep2View(
            currentWeight: .constant(70.0),
            heightCm: .constant(178),
            age: .constant(25),
            targetWeight: .constant(75.0),
            onContinue: {},
            onBack: {}
        )
        .padding(.horizontal, 20)
    }
}

#Preview("Recomposición") {
    ZStack {
        AmbientBackground()
        OnboardingStep2View(
            currentWeight: .constant(75.0),
            heightCm: .constant(178),
            age: .constant(28),
            targetWeight: .constant(75.1),
            onContinue: {},
            onBack: {}
        )
        .padding(.horizontal, 20)
    }
}

#Preview("Alerta IMC bajo") {
    ZStack {
        AmbientBackground()
        OnboardingStep2View(
            currentWeight: .constant(60.0),
            heightCm: .constant(175),
            age: .constant(24),
            targetWeight: .constant(48.0),
            onContinue: {},
            onBack: {}
        )
        .padding(.horizontal, 20)
    }
}
