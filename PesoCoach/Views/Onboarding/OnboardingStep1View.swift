import SwiftUI

/// Pantalla 1 · Onboarding Paso 1 (guia-diseño.md §4 Pantalla 1 y docs/design/01-onboarding.png).
struct OnboardingStep1View: View {
    @Binding var selectedGoal: UserProfile.FitnessGoal
    var onContinue: () -> Void
    var onGoToAuth: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Progreso
            ProgressSegments(totalSegments: 3, currentStep: 1)
                .padding(.top, 16)
            
            Text("PASO 1 DE 3")
                .font(.labelTag)
                .tracking(1.0)
                .foregroundStyle(Palette.redText)
            
            // Titular
            VStack(alignment: .leading, spacing: 8) {
                SerifHeadline(text: "¿Qué quieres *conseguir?*")
                
                Text("Diseñaremos tu plan en torno a este objetivo.")
                    .font(.bodyText)
                    .foregroundStyle(Palette.textSecondary)
            }
            .padding(.bottom, 8)
            
            // Opciones de objetivo
            VStack(spacing: 12) {
                ForEach(UserProfile.FitnessGoal.allCases, id: \.self) { goal in
                    let isSelected = selectedGoal == goal
                    
                    Button {
                        withAnimation(.easeOut(duration: 0.18)) {
                            selectedGoal = goal
                        }
                    } label: {
                        HStack(alignment: .top, spacing: 14) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(goal.rawValue)
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundStyle(Palette.paper)
                                
                                Text(goal.subtitle)
                                    .font(.captionText)
                                    .foregroundStyle(Palette.textSecondary)
                                    .lineSpacing(2)
                            }
                            
                            Spacer()
                            
                            ZStack {
                                Circle()
                                    .fill(isSelected ? Palette.redHi : Color.clear)
                                    .frame(width: 22, height: 22)
                                    .overlay {
                                        Circle()
                                            .strokeBorder(isSelected ? Palette.redHi : Color.white.opacity(0.20), lineWidth: 1.5)
                                    }
                                
                                if isSelected {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundStyle(.white)
                                }
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .background {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .fill(.ultraThinMaterial)
                        } else {
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .fill(Palette.matte)
                        }
                    }
                    .overlay {
                        let shape = RoundedRectangle(cornerRadius: 22, style: .continuous)
                        if isSelected {
                            shape.strokeBorder(Palette.red.opacity(0.95), lineWidth: 1.5)
                                .shadow(color: Palette.red.opacity(0.28), radius: 8, x: 0, y: 0)
                        } else {
                            shape.strokeBorder(Color.white.opacity(0.06), lineWidth: 1)
                        }
                    }
                }
            }
            
            Spacer()
            
            // Botón continuar
            Button("Continuar →") {
                onContinue()
            }
            .buttonStyle(.primaryButton)
            
            // Enlace ya tengo cuenta
            HStack {
                Spacer()
                Button("Ya tengo cuenta") {
                    onGoToAuth()
                }
                .font(.bodyMedium)
                .foregroundStyle(Palette.textSecondary)
                Spacer()
            }
            .padding(.bottom, 16)
        }
    }
}

#Preview {
    ZStack {
        AmbientBackground()
        OnboardingStep1View(
            selectedGoal: .constant(.fatLoss),
            onContinue: {},
            onGoToAuth: {}
        )
        .padding(.horizontal, 20)
    }
}
