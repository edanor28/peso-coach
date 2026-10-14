import Foundation
import Observation

/// Protocolo de autenticación y perfil de usuario (guia-diseño.md §5 Navegación).
@MainActor
protocol AuthServiceProtocol: AnyObject {
    var currentUser: UserProfile? { get set }
    var isAuthenticated: Bool { get }
    var hasCompletedOnboarding: Bool { get }
    
    func signIn(email: String, password: String) async throws
    func signUp(email: String, password: String) async throws
    func signInWithApple() async throws
    func completeOnboarding(profile: UserProfile) async throws
    func signOut() async throws
    func deleteAccount() async throws
    func exportUserData() async throws -> String
}

/// Implementación Mock de AuthService para el Hito 0 (sin Firebase).
@MainActor
@Observable
final class MockAuthService: AuthServiceProtocol {
    var currentUser: UserProfile?
    var isAuthenticated: Bool
    var hasCompletedOnboarding: Bool
    
    init(isAuthenticated: Bool = true, hasCompletedOnboarding: Bool = true) {
        self.isAuthenticated = isAuthenticated
        self.hasCompletedOnboarding = hasCompletedOnboarding
        if isAuthenticated {
            self.currentUser = UserProfile.mockEduardo
        }
    }
    
    func signIn(email: String, password: String) async throws {
        // Simulación de acceso inmediato
        self.isAuthenticated = true
        self.hasCompletedOnboarding = true
        self.currentUser = UserProfile.mockEduardo
    }
    
    func signUp(email: String, password: String) async throws {
        self.isAuthenticated = true
        self.hasCompletedOnboarding = false
        self.currentUser = nil
    }
    
    func signInWithApple() async throws {
        self.isAuthenticated = true
        self.hasCompletedOnboarding = true
        self.currentUser = UserProfile.mockEduardo
    }
    
    func completeOnboarding(profile: UserProfile) async throws {
        self.currentUser = profile
        self.hasCompletedOnboarding = true
    }
    
    func signOut() async throws {
        self.isAuthenticated = false
        self.currentUser = nil
    }
    
    func deleteAccount() async throws {
        self.isAuthenticated = false
        self.currentUser = nil
        self.hasCompletedOnboarding = false
    }
    
    func exportUserData() async throws -> String {
        let mockData: [String: Any] = [
            "user": "Eduardo",
            "email": "eduardo@ejemplo.com",
            "rgpd_export_date": ISO8601DateFormatter().string(from: Date())
        ]
        let data = try JSONSerialization.data(withJSONObject: mockData, options: .prettyPrinted)
        return String(data: data, encoding: .utf8) ?? "{}"
    }
}
