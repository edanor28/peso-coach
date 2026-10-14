import SwiftUI
import Observation

/// Contenedor de servicios e inyección de dependencias (CONVENCIONES.md §1 y §3).
/// Las vistas y ViewModels solo interactúan con los protocolos, permitiendo
/// conmutar entre Mocks y Firebase de forma transparente para la interfaz.
@MainActor
@Observable
final class ServiceContainer {
    var auth: AuthServiceProtocol
    var plan: PlanServiceProtocol
    var weight: WeightServiceProtocol
    var session: WorkoutSessionServiceProtocol
    
    init(
        auth: AuthServiceProtocol = MockAuthService(),
        plan: PlanServiceProtocol = MockPlanService(),
        weight: WeightServiceProtocol = MockWeightService(),
        session: WorkoutSessionServiceProtocol = MockWorkoutSessionService()
    ) {
        self.auth = auth
        self.plan = plan
        self.weight = weight
        self.session = session
    }
    
    /// Contenedor en vivo conectado a Firebase Authentication y Firestore (Hito 1).
    static func live() -> ServiceContainer {
        ServiceContainer(
            auth: FirebaseAuthService(),
            plan: MockPlanService(), // La IA de Gemini se conecta en el Hito 2
            weight: FirestoreService(),
            session: MockWorkoutSessionService()
        )
    }
    
    /// Contenedor con datos de ejemplo para SwiftUI Previews y pruebas desconectadas.
    static func mock() -> ServiceContainer {
        ServiceContainer(
            auth: MockAuthService(),
            plan: MockPlanService(),
            weight: MockWeightService(),
            session: MockWorkoutSessionService()
        )
    }
    
    static let shared = ServiceContainer.live()
}

// MARK: - Inyección en Environment de SwiftUI

private struct ServiceContainerKey: EnvironmentKey {
    @MainActor static let defaultValue = ServiceContainer.mock()
}

extension EnvironmentValues {
    var services: ServiceContainer {
        get { self[ServiceContainerKey.self] }
        set { self[ServiceContainerKey.self] = newValue }
    }
}
