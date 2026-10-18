import Foundation
import Observation

/// Protocolo de generación y gestión del plan de entrenamiento (guia-diseño.md §4 Pantallas 3 y 6).
@MainActor
protocol PlanServiceProtocol: AnyObject {
    var currentPlan: WorkoutPlan? { get set }
    var isGenerating: Bool { get }
    
    func fetchPlan() async throws -> WorkoutPlan
    func regeneratePlan(profile: UserProfile) async throws -> WorkoutPlan
    func reset()
    func startObserving(userId: String)
}

/// Implementación Mock de PlanService para el Hito 0 (sin Gemini ni Firestore).
@MainActor
@Observable
final class MockPlanService: PlanServiceProtocol {
    var currentPlan: WorkoutPlan?
    var isGenerating: Bool = false
    private var variantIndex: Int = 0
    
    init() {
        self.currentPlan = WorkoutPlan.mockWeekPlan
    }
    
    func fetchPlan() async throws -> WorkoutPlan {
        if let currentPlan {
            return currentPlan
        }
        let plan = WorkoutPlan.mockWeekPlan
        self.currentPlan = plan
        return plan
    }
    
    func regeneratePlan(profile: UserProfile) async throws -> WorkoutPlan {
        self.isGenerating = true
        defer { self.isGenerating = false }
        // Simulación de retardo de la IA creando el plan
        try await Task.sleep(nanoseconds: 2_500_000_000)
        variantIndex = (variantIndex + 1) % 3
        let plan = WorkoutPlan.generateCustomPlan(for: profile, variant: variantIndex)
        self.currentPlan = plan
        return plan
    }
    
    func reset() {
        self.currentPlan = nil
    }
    
    func startObserving(userId: String) {
        // En mock no observa Firestore
    }
}
