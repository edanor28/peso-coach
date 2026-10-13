import SwiftUI

@main
struct PesoCoachApp: App {
    @State private var services = ServiceContainer.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.services, services)
                .preferredColorScheme(.dark)
        }
    }
}
