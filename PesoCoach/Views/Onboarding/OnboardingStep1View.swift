import SwiftUI

/// Pantalla 1 · Onboarding Paso 1 (guia-diseño.md §4 Pantalla 1 y docs/design/01-onboarding.png).
struct OnboardingStep1View: View {
    @Environment(\.services) private var services
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    @Binding var selectedGoal: UserProfile.FitnessGoal
    var onContinue: () -> Void
    var onGoToAuth: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Progreso y acción opcional de cerrar sesión si ya está autenticado
            HStack(alignment: .center) {
                ProgressSegments(totalSegments: 3, currentStep: 1)
                
                if services.auth.isAuthenticated {
                    Button {
                        Task {
                            do {
                                try await services.auth.signOut()
                                onGoToAuth()
                            } catch {
                                onGoToAuth()
                            }
                        }
                    } label: {
                        Text("Cerrar sesión")
                            .font(.captionText)
                            .foregroundStyle(Palette.textTertiary)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(.leading, 8)
                }
            }
            .padding(.top, 16)
            
            Text("PASO 1 DE 3")
                .font(.labelTag)
                .tracking(1.0)
                .foregroundStyle(Palette.textSecondary)
            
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
                        if reduceMotion {
                            selectedGoal = goal
                        } else {
                            withAnimation(.easeOut(duration: 0.18)) {
                                selectedGoal = goal
                            }
                        }
                    } label: {
                        HStack(alignment: .center, spacing: 14) {
                            // Contenedor de icono a la izquierda (guia-diseño.md §2.3 y C2)
                            ZStack {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(isSelected ? Palette.red.opacity(0.18) : Color.white.opacity(0.06))
                                    .frame(width: 44, height: 44)
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .strokeBorder(isSelected ? Palette.red.opacity(0.40) : Color.white.opacity(0.08), lineWidth: 1)
                                    }
                                
                                Image(systemName: goal.iconName)
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundStyle(isSelected ? Palette.redText : Palette.textSecondary)
                            }
                            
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
                        let shape = RoundedRectangle(cornerRadius: 22, style: .continuous)
                        if isSelected {
                            shape.fill(.ultraThinMaterial)
                            shape.fill(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.15),
                                        Color.white.opacity(0.05)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        } else {
                            shape.fill(Palette.matte)
                        }
                    }
                    .overlay {
                        let shape = RoundedRectangle(cornerRadius: 22, style: .continuous)
                        if isSelected {
                            shape.strokeBorder(Palette.red.opacity(0.95), lineWidth: 1.5)
                                .shadow(color: Palette.red.opacity(0.28), radius: 10, x: 0, y: 2)
                        } else {
                            shape.strokeBorder(Color.white.opacity(0.06), lineWidth: 1)
                        }
                    }
                }
            }
            .sensoryFeedback(.selection, trigger: selectedGoal)
            
            Spacer()
            
            // Botón continuar
            Button("Continuar →") {
                onContinue()
            }
            .buttonStyle(.primaryButton)
            
            // Enlace ya tengo cuenta con área táctil accesible de 44 pt mínima (solo si NO está autenticado)
            if !services.auth.isAuthenticated {
                HStack {
                    Spacer()
                    Button {
                        onGoToAuth()
                    } label: {
                        Text("Ya tengo cuenta")
                            .font(.bodyMedium)
                            .foregroundStyle(Palette.textSecondary)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Spacer()
                }
                .padding(.bottom, 16)
            } else {
                Spacer().frame(height: 16)
            }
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
