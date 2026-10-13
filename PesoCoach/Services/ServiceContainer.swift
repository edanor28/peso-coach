import SwiftUI
import Observation

/// Contenedor de servicios e inyección de dependencias (CONVENCIONES.md §1 y §3).
/// Las vistas y ViewModels solo interactúan con los protocolos, permitiendo
/// cambiar de Mocks a Firebase en el Hito 1 sin modificar la interfaz.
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
    
    /// Contenedor predeterminado con datos de ejemplo para el Hito 0.
    static let shared = ServiceContainer()
}

// MARK: - Inyección en Environment de SwiftUI

private struct ServiceContainerKey: EnvironmentKey {
    @MainActor static let defaultValue = ServiceContainer.shared
}

extension EnvironmentValues {
    var services: ServiceContainer {
        get { self[ServiceContainerKey.self] }
        set { self[ServiceContainerKey.self] = newValue }
    }
}
