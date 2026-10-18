import SwiftUI

enum AppRoute: Equatable {
    case unauthenticated
    case onboarding
    case generatingPlan
    case mainApp
    case activeSession(DailyWorkout)
    case activeRest
    case sessionSummary(WorkoutSessionRecord)
}

/// Enrutador principal de la aplicación PesoCoach (guia-diseño.md §5 Navegación y BUG-02).
struct ContentView: View {
    @Environment(\.services) private var services
    
    @State private var currentRoute: AppRoute = .unauthenticated
    @State private var activeWorkout: DailyWorkout?
    @State private var authInitialSignUp: Bool = false
    @State private var isInitialized: Bool = false
    @State private var showInterruptedSessionAlert: Bool = false
    
    var body: some View {
        ZStack {
            // Fondo base negro cálido opaco para evitar parpadeos transparentes y pantallas fantasma
            Palette.ink.ignoresSafeArea()
            
            switch currentRoute {
            case .unauthenticated:
                AuthView(
                    initialIsSignUp: authInitialSignUp,
                    onLoginSuccess: { hasCompletedOnboarding in
                        withAnimation(.easeInOut(duration: 0.25)) {
                            if hasCompletedOnboarding {
                                currentRoute = .mainApp
                                if services.session.hasInterruptedSession {
                                    showInterruptedSessionAlert = true
                                }
                            } else {
                                currentRoute = .onboarding
                            }
                        }
                    }
                )
                .id("route_auth_\(authInitialSignUp)")
                .transition(.opacity)
                
            case .onboarding:
                OnboardingContainerView(
                    onFinishedOnboarding: {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            currentRoute = .generatingPlan
                        }
                    },
                    onGoToAuth: {
                        authInitialSignUp = false
                        withAnimation(.easeInOut(duration: 0.25)) {
                            currentRoute = .unauthenticated
                        }
                    }
                )
                .id("route_onboarding")
                .transition(.opacity)
                
            case .generatingPlan:
                GeneratingPlanView(onPlanReady: {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        currentRoute = .mainApp
                    }
                })
                .id("route_generatingPlan")
                .transition(.opacity)
                
            case .mainApp:
                MainTabView(
                    onStartWorkout: { workout in
                        activeWorkout = workout
                        withAnimation(.easeInOut(duration: 0.25)) {
                            currentRoute = .activeSession(workout)
                        }
                    },
                    onRegeneratePlan: {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            currentRoute = .generatingPlan
                        }
                    },
                    onSignOut: {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            currentRoute = .unauthenticated
                        }
                    }
                )
                .id("route_mainApp")
                .transition(.opacity)
                
            case .activeSession(let workout):
                SessionView(
                    workout: workout,
                    onClose: {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            currentRoute = .mainApp
                        }
                    },
                    onSetCompleted: {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            currentRoute = .activeRest
                        }
                    },
                    onSessionCompleted: { record in
                        withAnimation(.easeInOut(duration: 0.25)) {
                            currentRoute = .sessionSummary(record)
                        }
                    }
                )
                .id("route_session_\(workout.id)")
                .transition(.opacity)
                
            case .activeRest:
                RestView(
                    onRestFinished: {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            if let workout = activeWorkout {
                                currentRoute = .activeSession(workout)
                            } else {
                                currentRoute = .mainApp
                            }
                        }
                    },
                    onClose: {
                        services.session.endSession()
                        withAnimation(.easeInOut(duration: 0.25)) {
                            currentRoute = .mainApp
                        }
                    }
                )
                .id("route_rest")
                .transition(.opacity)
                
            case .sessionSummary(let record):
                SessionSummaryView(
                    record: record,
                    workout: activeWorkout,
                    onFinish: { perceivedEffort in
                        // BUG-17: Persistir sesión en el estado del usuario
                        if var user = services.auth.currentUser {
                            user.completedSessionsCount += 1
                            services.auth.currentUser = user
                        }
                        
                        // Guardar esfuerzo y aplicar progresión en servicio
                        Task {
                            try? await services.session.applySessionProgression(
                                effort: perceivedEffort,
                                record: record,
                                workout: activeWorkout
                            )
                        }
                        
                        // Aplicar sobrecarga progresiva adaptativa al plan en memoria
                        if var plan = services.plan.currentPlan {
                            for i in 0..<plan.days.count {
                                if plan.days[i].id == record.workoutId {
                                    if record.completedExercisesCount == record.totalExercisesCount && record.totalExercisesCount > 0 {
                                        plan.days[i].status = .done
                                    }
                                }
                            }
                            
                            if let resolved = activeWorkout ?? plan.days.first(where: { $0.id == record.workoutId }) {
                                let adjustments = AdaptiveProgressionEngine.calculateAdjustments(workout: resolved, effort: perceivedEffort)
                                plan = AdaptiveProgressionEngine.applyProgressions(to: plan, workoutId: record.workoutId, adjustments: adjustments)
                            }
                            services.plan.currentPlan = plan
                        }
                        
                        withAnimation(.easeInOut(duration: 0.25)) {
                            currentRoute = .mainApp
                        }
                    }
                )
                .id("route_summary_\(record.id)")
                .transition(.opacity)
            }
        }
        .preferredColorScheme(.dark)
        .alert("Entrenamiento sin finalizar", isPresented: $showInterruptedSessionAlert) {
            Button("Reanudar") {
                if let restoredWorkout = services.session.restoreInterruptedSession() {
                    activeWorkout = restoredWorkout
                    withAnimation(.easeInOut(duration: 0.25)) {
                        if services.session.isResting {
                            currentRoute = .activeRest
                        } else {
                            currentRoute = .activeSession(restoredWorkout)
                        }
                    }
                }
            }
            Button("Descartar", role: .destructive) {
                services.session.discardInterruptedSession()
            }
        } message: {
            Text("Detectamos una sesión previa (\(services.session.interruptedWorkoutTitle ?? "Entrenamiento")). ¿Deseas retomar donde lo dejaste?")
        }
        .onAppear {
            if !isInitialized {
                isInitialized = true
                if services.auth.isAuthenticated {
                    if services.auth.hasCompletedOnboarding {
                        currentRoute = .mainApp
                        if services.session.hasInterruptedSession {
                            showInterruptedSessionAlert = true
                        }
                    } else {
                        currentRoute = .onboarding
                    }
                } else {
                    currentRoute = .unauthenticated
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
