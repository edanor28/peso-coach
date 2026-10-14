import Foundation
import Observation
import FirebaseAuth
import FirebaseFirestore

/// Implementación real de AuthServiceProtocol respaldada por Firebase Authentication y Firestore (Hito 1).
@MainActor
@Observable
final class FirebaseAuthService: AuthServiceProtocol {
    var currentUser: UserProfile?
    var isAuthenticated: Bool = false
    var hasCompletedOnboarding: Bool = false
    
    private let auth = Auth.auth()
    private let db = Firestore.firestore()
    nonisolated(unsafe) private var authStateHandle: AuthStateDidChangeListenerHandle?
    
    init() {
        registerAuthStateListener()
    }
    
    deinit {
        if let handle = authStateHandle {
            auth.removeStateDidChangeListener(handle)
        }
    }
    
    // MARK: - Estado de Autenticación
    
    private func registerAuthStateListener() {
        authStateHandle = auth.addStateDidChangeListener { [weak self] _, firebaseUser in
            guard let self = self else { return }
            Task { @MainActor in
                if let user = firebaseUser {
                    self.isAuthenticated = true
                    await self.loadUserProfile(userId: user.uid, fallbackEmail: user.email ?? "")
                } else {
                    self.isAuthenticated = false
                    self.currentUser = nil
                    self.hasCompletedOnboarding = false
                }
            }
        }
    }
    
    private func loadUserProfile(userId: String, fallbackEmail: String) async {
        do {
            let docSnapshot = try await db.collection("users").document(userId).getDocument()
            if docSnapshot.exists, let data = docSnapshot.data() {
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                let jsonData = try JSONSerialization.data(withJSONObject: data)
                let profile = try decoder.decode(UserProfile.self, from: jsonData)
                self.currentUser = profile
                self.hasCompletedOnboarding = true
            } else {
                // El usuario está autenticado pero aún no completó el onboarding
                self.currentUser = nil
                self.hasCompletedOnboarding = false
            }
        } catch {
            self.hasCompletedOnboarding = false
        }
    }
    
    // MARK: - AuthServiceProtocol
    
    func signIn(email: String, password: String) async throws {
        let authResult = try await auth.signIn(withEmail: email, password: password)
        self.isAuthenticated = true
        await loadUserProfile(userId: authResult.user.uid, fallbackEmail: authResult.user.email ?? email)
    }
    
    func signUp(email: String, password: String) async throws {
        let authResult = try await auth.createUser(withEmail: email, password: password)
        self.isAuthenticated = true
        self.currentUser = nil
        self.hasCompletedOnboarding = false
    }
    
    func signInWithApple() async throws {
        // En AltStore / SideStore con cuenta gratuita de Apple ID, esta capability
        // requiere verificación de provisionamiento según PENDIENTES.md.
        throw NSError(
            domain: "PesoCoach.Auth",
            code: 403,
            userInfo: [NSLocalizedDescriptionKey: "Sign in with Apple no disponible en este entorno de desarrollo."]
        )
    }
    
    func completeOnboarding(profile: UserProfile) async throws {
        guard let currentUid = auth.currentUser?.uid else {
            throw NSError(
                domain: "PesoCoach.Auth",
                code: 401,
                userInfo: [NSLocalizedDescriptionKey: "No hay sesión activa para guardar el perfil."]
            )
        }
        
        var updatedProfile = profile
        updatedProfile.id = currentUid
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(updatedProfile)
        guard let dict = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw NSError(domain: "PesoCoach.Serialization", code: 500)
        }
        
        try await db.collection("users").document(currentUid).setData(dict, merge: true)
        self.currentUser = updatedProfile
        self.hasCompletedOnboarding = true
    }
    
    func signOut() async throws {
        try auth.signOut()
        self.isAuthenticated = false
        self.currentUser = nil
        self.hasCompletedOnboarding = false
    }
    
    func deleteAccount() async throws {
        guard let user = auth.currentUser else { return }
        let uid = user.uid
        
        // 1. Borrar subcolección de pesos
        let weights = try await db.collection("users").document(uid).collection("weights").getDocuments()
        for doc in weights.documents {
            try await doc.reference.delete()
        }
        
        // 2. Borrar subcolección de planes
        let plans = try await db.collection("users").document(uid).collection("plans").getDocuments()
        for doc in plans.documents {
            try await doc.reference.delete()
        }
        
        // 3. Borrar subcolección de sesiones
        let sessions = try await db.collection("users").document(uid).collection("sessions").getDocuments()
        for doc in sessions.documents {
            try await doc.reference.delete()
        }
        
        // 4. Borrar documento raíz del usuario en Firestore
        try await db.collection("users").document(uid).delete()
        
        // 5. Borrar usuario en FirebaseAuth
        try await user.delete()
        
        self.isAuthenticated = false
        self.currentUser = nil
        self.hasCompletedOnboarding = false
    }
    
    func exportUserData() async throws -> String {
        guard let uid = auth.currentUser?.uid else { return "{}" }
        var exportDict: [String: Any] = [
            "exportedAt": ISO8601DateFormatter().string(from: Date()),
            "userId": uid,
            "email": auth.currentUser?.email ?? ""
        ]
        
        if let userDoc = try? await db.collection("users").document(uid).getDocument(), let userData = userDoc.data() {
            exportDict["profile"] = userData
        }
        
        if let weights = try? await db.collection("users").document(uid).collection("weights").getDocuments() {
            exportDict["weights"] = weights.documents.map { $0.data() }
        }
        
        if let plans = try? await db.collection("users").document(uid).collection("plans").getDocuments() {
            exportDict["plans"] = plans.documents.map { $0.data() }
        }
        
        if let sessions = try? await db.collection("users").document(uid).collection("sessions").getDocuments() {
            exportDict["sessions"] = sessions.documents.map { $0.data() }
        }
        
        let jsonData = try JSONSerialization.data(withJSONObject: exportDict, options: [.prettyPrinted, .sortedKeys])
        return String(data: jsonData, encoding: .utf8) ?? "{}"
    }
}
