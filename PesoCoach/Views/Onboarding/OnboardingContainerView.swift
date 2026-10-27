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
    @State private var selectedEnvironment: UserProfile.TrainingEnvironment = .equipmentHome
    @State private var selectedEquipment: [String] = ["Mancuernas"]
    @State private var isSilentMode: Bool = false
    @State private var isSaving: Bool = false
    @State private var isShowingErrorAlert: Bool = false
    @State private var currentAppError: AppError? = nil
    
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
                    selectedEnvironment: $selectedEnvironment,
                    selectedEquipment: $selectedEquipment,
                    isSilentMode: $isSilentMode,
                    isSaving: isSaving,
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
        .alert("Error al guardar perfil", isPresented: $isShowingErrorAlert, presenting: currentAppError) { _ in
            Button("Aceptar", role: .cancel) {}
        } message: { error in
            Text(error.localizedDescription)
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
        let currentUserId = services.auth.currentUser?.id ?? ""
        let currentUserEmail = services.auth.currentUser?.email ?? services.auth.currentUserEmail ?? ""
        
        guard !currentUserId.isEmpty, !currentUserEmail.isEmpty else {
            currentAppError = .unauthenticated
            isShowingErrorAlert = true
            isSaving = false
            return
        }
        
        let defaultName: String = {
            if let existingName = services.auth.currentUser?.name, !existingName.isEmpty, existingName != "Usuario" {
                return existingName
            }
            let emailPrefix = currentUserEmail.components(separatedBy: "@").first ?? ""
            if emailPrefix.isEmpty {
                return ""
            }
            return emailPrefix.prefix(1).uppercased() + emailPrefix.dropFirst()
        }()
        
        let memberSince = services.auth.accountCreationDate ?? services.auth.currentUser?.memberSince ?? Date()
        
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
            memberSince: memberSince,
            hasCompletedOnboarding: true,
            trainingEnvironment: selectedEnvironment,
            isSilentMode: isSilentMode
        )
        
        isSaving = true
        
        Task {
            do {
                // 1. Guardar perfil completo en Firestore
                try await services.auth.completeOnboarding(profile: profile)
                
                // 2. Tras completar el perfil con éxito, registrar el peso inicial
                _ = try await services.weight.addEntry(
                    weightKg: currentWeight,
                    date: Date(),
                    note: "Peso inicial de onboarding"
                )
                
                isSaving = false
                onFinishedOnboarding()
            } catch {
                isSaving = false
                currentAppError = AppError.from(error)
                isShowingErrorAlert = true
            }
        }
    }
}

#Preview {
    OnboardingContainerView(onFinishedOnboarding: {}, onGoToAuth: {})
}
