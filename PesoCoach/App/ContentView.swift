import SwiftUI

enum AppFlowState {
    case auth
    case onboarding
    case generatingPlan
    case mainTab
    case activeSession(DailyWorkout)
    case activeRest
    case sessionSummary(WorkoutSessionRecord)
}

/// Enrutador principal de la aplicación PesoCoach (guia-diseño.md §5 Navegación).
struct ContentView: View {
    @Environment(\.services) private var services
    
    @State private var currentFlow: AppFlowState = .mainTab
    @State private var activeWorkout: DailyWorkout?
    
    var body: some View {
        ZStack {
            switch currentFlow {
            case .auth:
                AuthView(onLoginSuccess: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        if services.auth.hasCompletedOnboarding {
                            currentFlow = .mainTab
                        } else {
                            currentFlow = .onboarding
                        }
                    }
                })
                .transition(.opacity)
                
            case .onboarding:
                OnboardingContainerView(
                    onFinishedOnboarding: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentFlow = .generatingPlan
                        }
                    },
                    onGoToAuth: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentFlow = .auth
                        }
                    }
                )
                .transition(.opacity)
                
            case .generatingPlan:
                GeneratingPlanView(onPlanReady: {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        currentFlow = .mainTab
                    }
                })
                .transition(.opacity)
                
            case .mainTab:
                MainTabView(
                    onStartWorkout: { workout in
                        activeWorkout = workout
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentFlow = .activeSession(workout)
                        }
                    },
                    onRegeneratePlan: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentFlow = .generatingPlan
                        }
                    },
                    onSignOut: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentFlow = .auth
                        }
                    }
                )
                .transition(.opacity)
                
            case .activeSession(let workout):
                SessionView(
                    workout: workout,
                    onClose: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentFlow = .mainTab
                        }
                    },
                    onSetCompleted: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentFlow = .activeRest
                        }
                    },
                    onSessionCompleted: { record in
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentFlow = .sessionSummary(record)
                        }
                    }
                )
                .transition(.opacity)
                
            case .activeRest:
                RestView(
                    onRestFinished: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            if let workout = activeWorkout {
                                currentFlow = .activeSession(workout)
                            } else {
                                currentFlow = .mainTab
                            }
                        }
                    },
                    onClose: {
                        services.session.endSession()
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentFlow = .mainTab
                        }
                    }
                )
                .transition(.opacity)
                
            case .sessionSummary(let record):
                SessionSummaryView(
                    record: record,
                    onFinish: { perceivedEffort in
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentFlow = .mainTab
                        }
                    }
                )
                .transition(.opacity)
            }
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
