import SwiftUI

/// Vista contenedora principal con la Tab Bar flotante de cristal
/// (guia-diseño.md §4 y §5 Navegación).
struct MainTabView: View {
    @State private var selectedTab: TabItem = .hoy
    
    var onStartWorkout: (DailyWorkout) -> Void
    var onRegeneratePlan: () -> Void
    var onSignOut: () -> Void
    
    var body: some View {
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
                .background {
                    LinearGradient(
                        colors: [
                            Palette.ink.opacity(0.0),
                            Palette.ink.opacity(0.65),
                            Palette.ink.opacity(0.85)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea(edges: .bottom)
                }
        }
        .background {
            AmbientBackground(
                topSpotOffset: CGSize(width: -120, height: -300),
                bottomSpotOffset: CGSize(width: 110, height: 260)
            )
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
