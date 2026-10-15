import SwiftUI

/// Pantalla 10 · Onboarding Paso 2 (guia-diseño.md §4 Pantalla 10 y docs/design/10-onboarding-02.png).
struct OnboardingStep2View: View {
    @Binding var currentWeight: Double
    @Binding var heightCm: Int
    @Binding var age: Int
    @Binding var targetWeight: Double
    
    @State private var activeCard: Int = 0 // 0: peso, 1: altura, 2: edad, 3: meta
    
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
                
                // Rejilla 2x2 de NumberCard
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        NumberCard(
                            title: "Peso actual",
                            formattedValue: String(format: "%.1f", currentWeight).replacingOccurrences(of: ".", with: ","),
                            unit: "kg",
                            isSelected: activeCard == 0,
                            onDecrement: {
                                activeCard = 0
                                currentWeight = max(35.0, currentWeight - 0.5)
                            },
                            onIncrement: {
                                activeCard = 0
                                currentWeight = min(250.0, currentWeight + 0.5)
                            },
                            onTap: { activeCard = 0 }
                        )
                        
                        NumberCard(
                            title: "Altura",
                            formattedValue: "\(heightCm)",
                            unit: "cm",
                            isSelected: activeCard == 1,
                            onDecrement: {
                                activeCard = 1
                                heightCm = max(120, heightCm - 1)
                            },
                            onIncrement: {
                                activeCard = 1
                                heightCm = min(230, heightCm + 1)
                            },
                            onTap: { activeCard = 1 }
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
                                age = max(16, age - 1)
                            },
                            onIncrement: {
                                activeCard = 2
                                age = min(100, age + 1)
                            },
                            onTap: { activeCard = 2 }
                        )
                        
                        NumberCard(
                            title: "Peso objetivo",
                            formattedValue: String(format: "%.1f", targetWeight).replacingOccurrences(of: ".", with: ","),
                            unit: "kg",
                            isSelected: activeCard == 3,
                            onDecrement: {
                                activeCard = 3
                                targetWeight = max(35.0, targetWeight - 0.5)
                            },
                            onIncrement: {
                                activeCard = 3
                                targetWeight = min(250.0, targetWeight + 0.5)
                            },
                            onTap: { activeCard = 3 }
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
