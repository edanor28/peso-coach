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
    var notifications: NotificationServiceProtocol
    var catalog: ExerciseCatalogRepositoryProtocol
    var mediaCache: ExerciseMediaCacheManaging
    
    init(
        auth: AuthServiceProtocol,
        plan: PlanServiceProtocol,
        weight: WeightServiceProtocol,
        session: WorkoutSessionServiceProtocol,
        notifications: NotificationServiceProtocol,
        catalog: ExerciseCatalogRepositoryProtocol = ExerciseCatalogRepository(),
        mediaCache: ExerciseMediaCacheManaging = ExerciseMediaCacheManager()
    ) {
        self.auth = auth
        self.plan = plan
        self.weight = weight
        self.session = session
        self.notifications = notifications
        self.catalog = catalog
        self.mediaCache = mediaCache
    }
    
    convenience init() {
        self.init(
            auth: MockAuthService(),
            plan: MockPlanService(),
            weight: MockWeightService(),
            session: MockWorkoutSessionService(),
            notifications: MockNotificationService()
        )
    }
    
    /// Contenedor en vivo conectado a Firebase y Gemini (Hitos 1, 2 y 3).
    static func live() -> ServiceContainer {
        let notif = NotificationService()
        return ServiceContainer(
            auth: FirebaseAuthService(),
            plan: FirestorePlanService(),
            weight: FirestoreService(),
            session: FirestoreWorkoutSessionService(notifications: notif),
            notifications: notif
        )
    }
    
    /// Contenedor con datos de ejemplo para SwiftUI Previews y pruebas desconectadas.
    static func mock() -> ServiceContainer {
        ServiceContainer(
            auth: MockAuthService(),
            plan: MockPlanService(),
            weight: MockWeightService(),
            session: MockWorkoutSessionService(),
            notifications: MockNotificationService()
        )
    }
    
    @MainActor static let shared = ServiceContainer.live()
    
    /// Limpia en memoria los datos del usuario saliente para garantizar aislamiento entre sesiones (BUG-01).
    func resetSessionState() {
        weight.reset()
        plan.reset()
        session.endSession()
    }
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
