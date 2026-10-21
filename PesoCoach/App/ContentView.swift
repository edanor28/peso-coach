import SwiftUI

enum AppRoute: Equatable {
    case unauthenticated
    case onboarding
    case generatingPlan
    case mainApp
    case activeSession(DailyWorkout)
    case activeRest
    case sessionSummary(WorkoutSessionRecord, DailyWorkout)
}

/// Enrutador principal de la aplicación PesoCoach (guia-diseño.md §5 Navegación y BUG-02).
struct ContentView: View {
    @Environment(\.services) private var services
    @Environment(\.scenePhase) private var scenePhase
    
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
                .background(Palette.ink)
                .transition(.asymmetric(insertion: .opacity, removal: .identity))
                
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
                .background(Palette.ink)
                .transition(.asymmetric(insertion: .opacity, removal: .identity))
                
            case .generatingPlan:
                GeneratingPlanView(onPlanReady: {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        currentRoute = .mainApp
                    }
                })
                .id("route_generatingPlan")
                .background(Palette.ink)
                .transition(.asymmetric(insertion: .opacity, removal: .identity))
                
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
                .background(Palette.ink)
                .transition(.asymmetric(insertion: .opacity, removal: .identity))
                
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
                    onSessionCompleted: { record, completedWorkout in
                        activeWorkout = completedWorkout
                        withAnimation(.easeInOut(duration: 0.25)) {
                            currentRoute = .sessionSummary(record, completedWorkout)
                        }
                    }
                )
                .id("route_session_\(workout.id)")
                .background(Palette.ink)
                .transition(.asymmetric(insertion: .opacity, removal: .identity))
                
            case .activeRest:
                RestView(
                    onRestFinished: {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            let workoutToResume = services.session.state?.workout ?? activeWorkout
                            if let workout = workoutToResume {
                                activeWorkout = workout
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
                .background(Palette.ink)
                .transition(.asymmetric(insertion: .opacity, removal: .identity))
                
            case .sessionSummary(let record, let completedWorkout):
                SessionSummaryView(
                    record: record,
                    workout: completedWorkout,
                    onFinish: { perceivedEffort in
                        // BUG-17: Persistir sesión en el estado del usuario
                        if var user = services.auth.currentUser {
                            user.completedSessionsCount += 1
                            services.auth.currentUser = user
                        }

                        // Guardar esfuerzo y aplicar progresión en servicio
                        Task {
                            do {
                                try await services.session.applySessionProgression(
                                    effort: perceivedEffort,
                                    record: record,
                                    workout: completedWorkout
                                )
                            } catch {
                                #if DEBUG
                                print("Error al aplicar progresión de sesión: \(error.localizedDescription)")
                                #endif
                            }
                        }

                        // Aplicar sobrecarga progresiva adaptativa al plan en memoria
                        if var plan = services.plan.currentPlan {
                            for i in 0..<plan.days.count {
                                if plan.days[i].id == record.workoutId {
                                    plan.days[i].status = .done
                                }
                            }

                            let adjustments = AdaptiveProgressionEngine.calculateAdjustments(workout: completedWorkout, effort: perceivedEffort)
                            plan = AdaptiveProgressionEngine.applyProgressions(to: plan, workoutId: record.workoutId, adjustments: adjustments)
                            services.plan.currentPlan = plan
                        }

                        withAnimation(.easeInOut(duration: 0.25)) {
                            currentRoute = .mainApp
                        }
                    }
                )
                .id("route_summary_\(record.id)")
                .background(Palette.ink)
                .transition(.asymmetric(insertion: .opacity, removal: .identity))
            }
        }
        .preferredColorScheme(.dark)
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                services.session.refreshTimers()
            }
        }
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
