import SwiftUI

/// Vista contenedora principal con la Tab Bar flotante de cristal
/// (guia-diseño.md §4 y §5 Navegación).
struct MainTabView: View {
    @State private var selectedTab: TabItem = .hoy
    
    var onStartWorkout: (DailyWorkout) -> Void
    var onRegeneratePlan: () -> Void
    var onSignOut: () -> Void
    
    var body: some View {
        ZStack {
            AmbientBackground(
                topSpotOffset: CGSize(width: -100, height: -120),
                bottomSpotOffset: CGSize(width: 100, height: 220),
                showThirdSpot: true,
                thirdSpotOffset: CGSize(width: -70, height: 70)
            )
            .ignoresSafeArea()
            
            Group {
                switch selectedTab {
                case .hoy:
                    HoyView(
                        onStartWorkout: onStartWorkout,
                        onNavigateToPlan: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedTab = .plan
                            }
                        }
                    )
                case .plan:
                    PlanView(onRegeneratePlan: onRegeneratePlan)
                case .progreso:
                    ProgressView()
                case .perfil:
                    ProfileView(onSignOut: onSignOut)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                FloatingTabBar(selectedTab: $selectedTab)
                    .padding(.top, 10)
                    .background {
                        LinearGradient(
                            stops: [
                                .init(color: Palette.ink.opacity(0.0), location: 0.0),
                                .init(color: Palette.ink.opacity(0.50), location: 0.35),
                                .init(color: Palette.ink.opacity(0.85), location: 0.75),
                                .init(color: Palette.ink, location: 1.0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .ignoresSafeArea(edges: .bottom)
                    }
            }
        }
    }
}

#Preview {
    MainTabView(
        onStartWorkout: { _ in },
        onRegeneratePlan: {},
        onSignOut: {}
    )
}
