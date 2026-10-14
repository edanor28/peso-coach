import SwiftUI

/// Vista contenedora principal con la Tab Bar flotante de cristal
/// (guia-diseño.md §4 y §5 Navegación).
struct MainTabView: View {
    @State private var selectedTab: TabItem = .hoy
    
    var onStartWorkout: (DailyWorkout) -> Void
    var onRegeneratePlan: () -> Void
    var onSignOut: () -> Void
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Fondo ambiental persistente en toda la app principal
            AmbientBackground(
                topSpotOffset: CGSize(width: -120, height: -300),
                bottomSpotOffset: CGSize(width: 110, height: 260)
            )
            
            // Contenido de la pestaña activa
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
            
            // Tab Bar flotante de cristal
            FloatingTabBar(selectedTab: $selectedTab)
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
