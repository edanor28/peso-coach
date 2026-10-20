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
    
    var currentUserEmail: String? {
        currentUser?.email ?? auth.currentUser?.email
    }
    
    var accountCreationDate: Date? {
        auth.currentUser?.metadata.creationDate ?? currentUser?.memberSince
    }
    
    private let auth = Auth.auth()
    private let db = Firestore.firestore()
    nonisolated(unsafe) private var authStateHandle: AuthStateDidChangeListenerHandle?
    
    init() {
        if let currentAuthUser = auth.currentUser {
            self.isAuthenticated = true
            let localCompleted = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding_\(currentAuthUser.uid)")
            self.hasCompletedOnboarding = localCompleted
        }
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
                var memberDate = auth.currentUser?.metadata.creationDate ?? Date()
                if let ts = data["memberSince"] as? Timestamp {
                    memberDate = ts.dateValue()
                } else if let str = data["memberSince"] as? String {
                    let formatter = ISO8601DateFormatter()
                    memberDate = formatter.date(from: str) ?? memberDate
                }
                
                let goalStr = data["primaryGoal"] as? String ?? ""
                let goal = UserProfile.FitnessGoal(rawValue: goalStr) ?? .fatLoss
                
                let expStr = data["experienceLevel"] as? String ?? ""
                let exp = UserProfile.ExperienceLevel(rawValue: expStr) ?? .intermediate
                
                let resolvedEmail = data["email"] as? String ?? fallbackEmail
                let resolvedName = data["name"] as? String
                    ?? resolvedEmail.components(separatedBy: "@").first?.capitalized
                    ?? "Usuario"
                
                let profile = UserProfile(
                    id: userId,
                    email: resolvedEmail,
                    name: resolvedName,
                    currentWeight: (data["currentWeight"] as? NSNumber)?.doubleValue ?? 75.0,
                    targetWeight: (data["targetWeight"] as? NSNumber)?.doubleValue ?? 70.0,
                    heightCm: (data["heightCm"] as? NSNumber)?.intValue ?? 170,
                    age: (data["age"] as? NSNumber)?.intValue ?? 30,
                    primaryGoal: goal,
                    daysPerWeek: (data["daysPerWeek"] as? NSNumber)?.intValue ?? 4,
                    experienceLevel: exp,
                    availableEquipment: data["availableEquipment"] as? [String] ?? ["Mancuernas"],
                    completedSessionsCount: (data["completedSessionsCount"] as? NSNumber)?.intValue ?? 0,
                    memberSince: memberDate,
                    hasCompletedOnboarding: true
                )
                
                self.currentUser = profile
                self.hasCompletedOnboarding = true
                UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding_\(userId)")
                UserDefaults.standard.set(resolvedName, forKey: "userName_\(userId)")
            } else {
                let localCompleted = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding_\(userId)")
                self.hasCompletedOnboarding = localCompleted
                if !localCompleted {
                    self.currentUser = nil
                }
            }
        } catch {
            let localCompleted = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding_\(userId)")
            self.hasCompletedOnboarding = localCompleted
        }
    }
    
    // MARK: - AuthServiceProtocol
    
    func signIn(email: String, password: String) async throws {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let authResult = try await auth.signIn(withEmail: cleanEmail, password: password)
        self.isAuthenticated = true
        await loadUserProfile(userId: authResult.user.uid, fallbackEmail: authResult.user.email ?? cleanEmail)
    }
    
    func signUp(email: String, password: String, name: String = "") async throws {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let authResult = try await auth.createUser(withEmail: cleanEmail, password: password)
        self.isAuthenticated = true
        self.hasCompletedOnboarding = false
        
        let resolvedName = name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? (cleanEmail.components(separatedBy: "@").first?.capitalized ?? "Usuario")
            : name.trimmingCharacters(in: .whitespacesAndNewlines)
            
        let tempProfile = UserProfile(
            id: authResult.user.uid,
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
            memberSince: authResult.user.metadata.creationDate ?? Date(),
            hasCompletedOnboarding: false
        )
        self.currentUser = tempProfile
        UserDefaults.standard.set(resolvedName, forKey: "userName_\(authResult.user.uid)")
    }
    
    func signInWithApple() async throws {
        throw NSError(
            domain: "PesoCoach.Auth",
            code: 403,
            userInfo: [NSLocalizedDescriptionKey: "Sign in with Apple no disponible en este entorno de desarrollo."]
        )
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
        try await auth.sendPasswordReset(withEmail: cleanEmail)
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
        updatedProfile.hasCompletedOnboarding = true
        if let creationDate = auth.currentUser?.metadata.creationDate {
            updatedProfile.memberSince = creationDate
        }
        
        let dict: [String: Any] = [
            "id": currentUid,
            "email": updatedProfile.email,
            "name": updatedProfile.name,
            "currentWeight": updatedProfile.currentWeight,
            "targetWeight": updatedProfile.targetWeight,
            "heightCm": updatedProfile.heightCm,
            "age": updatedProfile.age,
            "primaryGoal": updatedProfile.primaryGoal.rawValue,
            "daysPerWeek": updatedProfile.daysPerWeek,
            "experienceLevel": updatedProfile.experienceLevel.rawValue,
            "availableEquipment": updatedProfile.availableEquipment,
            "completedSessionsCount": updatedProfile.completedSessionsCount,
            "memberSince": ISO8601DateFormatter().string(from: updatedProfile.memberSince)
        ]
        
        try await db.collection("users").document(currentUid).setData(dict, merge: true)
        self.currentUser = updatedProfile
        self.hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding_\(currentUid)")
        UserDefaults.standard.set(updatedProfile.name, forKey: "userName_\(currentUid)")
    }
    
    func signOut() async throws {
        try auth.signOut()
        self.isAuthenticated = false
        self.currentUser = nil
        self.hasCompletedOnboarding = false
    }
    
    func deleteAccount() async throws {
        guard let user = auth.currentUser else {
            self.isAuthenticated = false
            self.currentUser = nil
            self.hasCompletedOnboarding = false
            return
        }
        let uid = user.uid
        
        // 1. Borrar subcolección de pesos
        do {
            let weights = try await db.collection("users").document(uid).collection("weights").getDocuments()
            for doc in weights.documents {
                try await doc.reference.delete()
            }
        } catch {
            #if DEBUG
            print("Aviso al borrar colección weights: \(error.localizedDescription)")
            #endif
        }
        
        // 2. Borrar subcolección de planes
        do {
            let plans = try await db.collection("users").document(uid).collection("plans").getDocuments()
            for doc in plans.documents {
                try await doc.reference.delete()
            }
        } catch {
            #if DEBUG
            print("Aviso al borrar colección plans: \(error.localizedDescription)")
            #endif
        }
        
        // 3. Borrar subcolección de sesiones
        do {
            let sessions = try await db.collection("users").document(uid).collection("sessions").getDocuments()
            for doc in sessions.documents {
                try await doc.reference.delete()
            }
        } catch {
            #if DEBUG
            print("Aviso al borrar colección sessions: \(error.localizedDescription)")
            #endif
        }
        
        // 4. Borrar documento raíz del usuario en Firestore
        do {
            try await db.collection("users").document(uid).delete()
        } catch {
            #if DEBUG
            print("Aviso al borrar documento de usuario: \(error.localizedDescription)")
            #endif
        }
        
        // 5. Borrar usuario en FirebaseAuth (operación crítica de credenciales)
        do {
            try await user.delete()
        } catch {
            // Si Firebase requiere relogin o falla, deslogueamos para evitar sesión fantasma
            do {
                try auth.signOut()
            } catch {
                #if DEBUG
                print("Error al cerrar sesión de rescate: \(error.localizedDescription)")
                #endif
            }
            throw error
        }
        
        UserDefaults.standard.removeObject(forKey: "hasCompletedOnboarding_\(uid)")
        UserDefaults.standard.removeObject(forKey: "userName_\(uid)")
        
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
        
        do {
            let userDoc = try await db.collection("users").document(uid).getDocument()
            if let userData = userDoc.data() {
                exportDict["profile"] = userData
            }
        } catch {
            #if DEBUG
            print("Aviso al exportar perfil: \(error.localizedDescription)")
            #endif
        }
        
        do {
            let weights = try await db.collection("users").document(uid).collection("weights").getDocuments()
            exportDict["weights"] = weights.documents.map { $0.data() }
        } catch {
            #if DEBUG
            print("Aviso al exportar pesos: \(error.localizedDescription)")
            #endif
        }
        
        do {
            let plans = try await db.collection("users").document(uid).collection("plans").getDocuments()
            exportDict["plans"] = plans.documents.map { $0.data() }
        } catch {
            #if DEBUG
            print("Aviso al exportar planes: \(error.localizedDescription)")
            #endif
        }
        
        do {
            let sessions = try await db.collection("users").document(uid).collection("sessions").getDocuments()
            exportDict["sessions"] = sessions.documents.map { $0.data() }
        } catch {
            #if DEBUG
            print("Aviso al exportar sesiones: \(error.localizedDescription)")
            #endif
        }
        
        let sanitizedExport = exportDict.sanitizingFirestoreTypes()
        let jsonData = try JSONSerialization.data(withJSONObject: sanitizedExport, options: [.prettyPrinted, .sortedKeys])
        return String(data: jsonData, encoding: .utf8) ?? "{}"
    }
}
