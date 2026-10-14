import SwiftUI
import FirebaseCore

@main
struct PesoCoachApp: App {
    @State private var services: ServiceContainer
    
    init() {
        FirebaseApp.configure()
        _services = State(initialValue: ServiceContainer.live())
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.services, services)
                .preferredColorScheme(.dark)
        }
    }
}
