import Foundation
import Observation

/// Protocolo de autenticación y perfil de usuario (guia-diseño.md §5 Navegación).
@MainActor
protocol AuthServiceProtocol: AnyObject {
    var currentUser: UserProfile? { get set }
    var isAuthenticated: Bool { get }
    var hasCompletedOnboarding: Bool { get set }
    var currentUserEmail: String? { get }
    var accountCreationDate: Date? { get }
    
    func signIn(email: String, password: String) async throws
    func signUp(email: String, password: String, name: String) async throws
    func signInWithApple() async throws
    func sendPasswordReset(email: String) async throws
    func completeOnboarding(profile: UserProfile) async throws
    func signOut() async throws
    func deleteAccount() async throws
    func exportUserData() async throws -> String
}

extension AuthServiceProtocol {
    func signUp(email: String, password: String) async throws {
        try await signUp(email: email, password: password, name: "")
    }
}

/// Implementación Mock de AuthService para el Hito 0 (sin Firebase).
@MainActor
@Observable
final class MockAuthService: AuthServiceProtocol {
    var currentUser: UserProfile?
    var isAuthenticated: Bool
    var hasCompletedOnboarding: Bool
    
    var currentUserEmail: String? {
        currentUser?.email
    }
    
    var accountCreationDate: Date? {
        currentUser?.memberSince
    }
    
    private static var registeredEmails: Set<String> = []
    
    init(isAuthenticated: Bool = false, hasCompletedOnboarding: Bool = false) {
        self.isAuthenticated = isAuthenticated
        self.hasCompletedOnboarding = hasCompletedOnboarding
        if isAuthenticated {
            self.currentUser = UserProfile.mockEduardo
        }
    }
    
    func signIn(email: String, password: String) async throws {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let hasCompleted = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding_\(cleanEmail)")
        let name = UserDefaults.standard.string(forKey: "userName_\(cleanEmail)")
            ?? cleanEmail.components(separatedBy: "@").first?.capitalized
            ?? "Usuario"
        
        self.isAuthenticated = true
        self.hasCompletedOnboarding = hasCompleted
        self.currentUser = UserProfile(
            id: "user_\(cleanEmail)",
            email: cleanEmail,
            name: name,
            currentWeight: 75.0,
            targetWeight: 70.0,
            heightCm: 170,
            age: 30,
            primaryGoal: .fatLoss,
            daysPerWeek: 4,
            experienceLevel: .intermediate,
            availableEquipment: ["Mancuernas", "Barra", "Banco regulable"],
            completedSessionsCount: 0,
            memberSince: Date(),
            hasCompletedOnboarding: hasCompleted
        )
    }
    
    func signUp(email: String, password: String, name: String) async throws {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if MockAuthService.registeredEmails.contains(cleanEmail) {
            throw NSError(
                domain: "PesoCoach.Auth",
                code: 409,
                userInfo: [NSLocalizedDescriptionKey: "No pudimos crear la cuenta. Revisa los datos o si el correo ya existe."]
            )
        }
        
        MockAuthService.registeredEmails.insert(cleanEmail)
        let resolvedName = name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? (cleanEmail.components(separatedBy: "@").first?.capitalized ?? "Usuario")
            : name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        UserDefaults.standard.set(resolvedName, forKey: "userName_\(cleanEmail)")
        
        self.isAuthenticated = true
        self.hasCompletedOnboarding = false
        self.currentUser = UserProfile(
            id: "user_\(cleanEmail)",
            email: cleanEmail,
            name: resolvedName,
            currentWeight: 75.0,
            targetWeight: 70.0,
            heightCm: 170,
            age: 30,
            primaryGoal: .fatLoss,
            daysPerWeek: 4,
            experienceLevel: .intermediate,
            availableEquipment: ["Mancuernas"],
            completedSessionsCount: 0,
            memberSince: Date(),
            hasCompletedOnboarding: false
        )
    }
    
    func signInWithApple() async throws {
        self.isAuthenticated = true
        self.hasCompletedOnboarding = true
        self.currentUser = UserProfile.mockEduardo
    }
    
    func sendPasswordReset(email: String) async throws {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard cleanEmail.contains("@"), cleanEmail.contains(".") else {
            throw NSError(
                domain: "PesoCoach.Auth",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "Introduce un correo electrónico válido."]
            )
        }
    }
    
    func completeOnboarding(profile: UserProfile) async throws {
        var updated = profile
        updated.hasCompletedOnboarding = true
        self.currentUser = updated
        self.hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding_\(profile.email.lowercased())")
        UserDefaults.standard.set(profile.name, forKey: "userName_\(profile.email.lowercased())")
    }
    
    func signOut() async throws {
        self.isAuthenticated = false
        self.currentUser = nil
        self.hasCompletedOnboarding = false
    }
    
    func deleteAccount() async throws {
        if let email = currentUser?.email.lowercased() {
            MockAuthService.registeredEmails.remove(email)
            UserDefaults.standard.removeObject(forKey: "hasCompletedOnboarding_\(email)")
            UserDefaults.standard.removeObject(forKey: "userName_\(email)")
        }
        self.isAuthenticated = false
        self.currentUser = nil
        self.hasCompletedOnboarding = false
    }
    
    func exportUserData() async throws -> String {
        let name = currentUser?.name ?? "Usuario"
        let email = currentUser?.email ?? "usuario@ejemplo.com"
        let mockData: [String: Any] = [
            "user": name,
            "email": email,
            "rgpd_export_date": ISO8601DateFormatter().string(from: Date())
        ]
        let data = try JSONSerialization.data(withJSONObject: mockData, options: .prettyPrinted)
        return String(data: data, encoding: .utf8) ?? "{}"
    }
}
