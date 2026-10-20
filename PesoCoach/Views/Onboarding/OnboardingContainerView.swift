import SwiftUI

/// Contenedor de los 3 pasos de Onboarding (guia-diseño.md §4 Pantallas 1, 10 y 11).
struct OnboardingContainerView: View {
    @Environment(\.services) private var services
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    @State private var currentStep: Int = 1
    @State private var goal: UserProfile.FitnessGoal = .fatLoss
    @State private var currentWeight: Double = 75.0
    @State private var heightCm: Int = 170
    @State private var age: Int = 30
    @State private var targetWeight: Double = 70.0
    @State private var daysPerWeek: Int = 4
    @State private var experienceLevel: UserProfile.ExperienceLevel = .intermediate
    @State private var selectedEquipment: [String] = ["Mancuernas", "Barra", "Banco regulable"]
    
    var onFinishedOnboarding: () -> Void
    var onGoToAuth: () -> Void
    
    var body: some View {
        VStack {
            switch currentStep {
            case 1:
                OnboardingStep1View(
                    selectedGoal: $goal,
                    onContinue: {
                        goToStep(2)
                    },
                    onGoToAuth: onGoToAuth
                )
            case 2:
                OnboardingStep2View(
                    currentWeight: $currentWeight,
                    heightCm: $heightCm,
                    age: $age,
                    targetWeight: $targetWeight,
                    onContinue: {
                        goToStep(3)
                    },
                    onBack: {
                        goToStep(1)
                    }
                )
            case 3:
                OnboardingStep3View(
                    daysPerWeek: $daysPerWeek,
                    experienceLevel: $experienceLevel,
                    selectedEquipment: $selectedEquipment,
                    onCreatePlan: {
                        finishOnboarding()
                    },
                    onBack: {
                        goToStep(2)
                    }
                )
            default:
                EmptyView()
            }
        }
        .padding(.horizontal, 20)
        .background {
            AmbientBackground(
                topSpotOffset: CGSize(width: -100, height: -120),
                bottomSpotOffset: CGSize(width: 100, height: 220),
                showThirdSpot: true,
                thirdSpotOffset: CGSize(width: -70, height: 70)
            )
        }
    }
    
    private func goToStep(_ step: Int) {
        if reduceMotion {
            currentStep = step
        } else {
            withAnimation(.easeInOut(duration: 0.22)) {
                currentStep = step
            }
        }
    }
    
    private func finishOnboarding() {
        let currentUserId = services.auth.currentUser?.id ?? "user_\(UUID().uuidString.prefix(8))"
        let currentUserEmail = services.auth.currentUser?.email ?? "usuario@pesocoach.app"
        
        let defaultName: String = {
            if let existingName = services.auth.currentUser?.name, !existingName.isEmpty {
                return existingName
            }
            let emailPrefix = currentUserEmail.components(separatedBy: "@").first ?? "Usuario"
            return emailPrefix.prefix(1).uppercased() + emailPrefix.dropFirst()
        }()
        
        let profile = UserProfile(
            id: currentUserId,
            email: currentUserEmail,
            name: defaultName,
            currentWeight: currentWeight,
            targetWeight: targetWeight,
            heightCm: heightCm,
            age: age,
            primaryGoal: goal,
            daysPerWeek: daysPerWeek,
            experienceLevel: experienceLevel,
            availableEquipment: selectedEquipment,
            completedSessionsCount: 0,
            memberSince: Date(),
            hasCompletedOnboarding: true
        )
        
        Task {
            // Guardar peso inicial en el servicio de pesos para que ProgressView y ProfileView arranquen sincronizados
            do {
                _ = try await services.weight.addEntry(weightKg: currentWeight, date: Date(), note: "Peso inicial de onboarding")
            } catch {
                #if DEBUG
                print("Error al registrar peso inicial de onboarding: \(error.localizedDescription)")
                #endif
            }
            
            do {
                try await services.auth.completeOnboarding(profile: profile)
                onFinishedOnboarding()
            } catch {
                // Si la sincronización remota falla, avanzamos igualmente con los datos en memoria
                onFinishedOnboarding()
            }
        }
    }
}

#Preview {
    OnboardingContainerView(onFinishedOnboarding: {}, onGoToAuth: {})
}
