import SwiftUI
import FirebaseCore
import FirebaseFirestore

@main
struct PesoCoachApp: App {
    @State private var services: ServiceContainer
    
    init() {
        FirebaseApp.configure()
        
        // Hito 4: Habilitar persistencia de caché offline en Firestore
        let settings = Firestore.firestore().settings
        settings.cacheSettings = PersistentCacheSettings(sizeBytes: NSNumber(value: 100 * 1024 * 1024))
        Firestore.firestore().settings = settings
        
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
