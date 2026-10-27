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
                
                let resolvedEmail = data["email"] as? String ?? auth.currentUser?.email ?? fallbackEmail
                
                // Calcular nombre real a partir de UserDefaults o del correo
                let storedName = UserDefaults.standard.string(forKey: "userName_\(userId)")?.trimmingCharacters(in: .whitespacesAndNewlines)
                let emailPrefix = resolvedEmail.components(separatedBy: "@").first ?? ""
                let capitalizedPrefix = emailPrefix.prefix(1).uppercased() + emailPrefix.dropFirst()
                
                let rawName = (data["name"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
                let resolvedName: String
                if let raw = rawName, !raw.isEmpty, raw != "Usuario" {
                    resolvedName = raw
                } else if let stored = storedName, !stored.isEmpty, stored != "Usuario" {
                    resolvedName = stored
                } else {
                    resolvedName = capitalizedPrefix.isEmpty ? "Usuario" : capitalizedPrefix
                }
                
                // Si en Firestore el nombre era "Usuario" o estaba vacío y tenemos un nombre real, corregirlo
                if (rawName == nil || rawName == "Usuario" || rawName?.isEmpty == true) && resolvedName != "Usuario" {
                    Task {
                        do {
                            try await self.db.collection("users").document(userId).updateData(["name": resolvedName])
                        } catch {
                            #if DEBUG
                            print("Aviso al corregir nombre en Firestore: \(error.localizedDescription)")
                            #endif
                        }
                    }
                }
                
                let envString = data["trainingEnvironment"] as? String ?? "equipmentHome"
                let environment = UserProfile.TrainingEnvironment(rawValue: envString) ?? .equipmentHome
                let isSilent = data["isSilentMode"] as? Bool ?? false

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
                    hasCompletedOnboarding: true,
                    trainingEnvironment: environment,
                    isSilentMode: isSilent
                )
                
                self.currentUser = profile
                self.hasCompletedOnboarding = true
                UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding_\(userId)")
                UserDefaults.standard.set(resolvedName, forKey: "userName_\(userId)")
            } else {
                // El documento no existe aún en Firestore: construir perfil temporal real sin dejar currentUser = nil
                let localCompleted = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding_\(userId)")
                self.hasCompletedOnboarding = localCompleted
                
                let realEmail = auth.currentUser?.email ?? fallbackEmail
                let storedName = UserDefaults.standard.string(forKey: "userName_\(userId)")?.trimmingCharacters(in: .whitespacesAndNewlines)
                let emailPrefix = realEmail.components(separatedBy: "@").first ?? ""
                let capitalizedPrefix = emailPrefix.prefix(1).uppercased() + emailPrefix.dropFirst()
                
                let resolvedName: String
                if let stored = storedName, !stored.isEmpty, stored != "Usuario" {
                    resolvedName = stored
                } else {
                    resolvedName = capitalizedPrefix.isEmpty ? "Usuario" : capitalizedPrefix
                }
                
                let creationDate = auth.currentUser?.metadata.creationDate ?? Date()
                let tempProfile = UserProfile(
                    id: userId,
                    email: realEmail,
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
                    memberSince: creationDate,
                    hasCompletedOnboarding: localCompleted
                )
                self.currentUser = tempProfile
                UserDefaults.standard.set(resolvedName, forKey: "userName_\(userId)")
            }
        } catch {
            let localCompleted = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding_\(userId)")
            self.hasCompletedOnboarding = localCompleted
            
            let realEmail = auth.currentUser?.email ?? fallbackEmail
            let storedName = UserDefaults.standard.string(forKey: "userName_\(userId)")?.trimmingCharacters(in: .whitespacesAndNewlines)
            let emailPrefix = realEmail.components(separatedBy: "@").first ?? ""
            let capitalizedPrefix = emailPrefix.prefix(1).uppercased() + emailPrefix.dropFirst()
            let resolvedName: String
            if let storedName, !storedName.isEmpty {
                resolvedName = storedName
            } else if !capitalizedPrefix.isEmpty {
                resolvedName = capitalizedPrefix
            } else {
                resolvedName = "Usuario"
            }
            
            let creationDate = auth.currentUser?.metadata.creationDate ?? Date()
            let tempProfile = UserProfile(
                id: userId,
                email: realEmail,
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
                memberSince: creationDate,
                hasCompletedOnboarding: localCompleted
            )
            self.currentUser = tempProfile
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
        
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let emailPrefix = cleanEmail.components(separatedBy: "@").first ?? ""
        let capitalizedPrefix = emailPrefix.prefix(1).uppercased() + emailPrefix.dropFirst()
        let resolvedName = !trimmedName.isEmpty ? trimmedName : (capitalizedPrefix.isEmpty ? "Usuario" : capitalizedPrefix)
            
        let creationDate = authResult.user.metadata.creationDate ?? Date()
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
            memberSince: creationDate,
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
        
        let userDocRef = db.collection("users").document(currentUid)
        let docSnapshot = try await userDocRef.getDocument()
        let docExists = docSnapshot.exists
        
        var updatedProfile = profile
        updatedProfile.id = currentUid
        updatedProfile.hasCompletedOnboarding = true
        
        var dict: [String: Any] = [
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
            "trainingEnvironment": updatedProfile.trainingEnvironment.rawValue,
            "isSilentMode": updatedProfile.isSilentMode
        ]
        
        if docExists {
            // El documento ya existe: NO incluir memberSince (inmutable según areImmutableFieldsUnchanged)
            // ni completedSessionsCount (para no resetear el historial de sesiones)
            if let existingData = docSnapshot.data() {
                if let count = existingData["completedSessionsCount"] as? Int {
                    updatedProfile.completedSessionsCount = count
                }
                if let memberSinceStr = existingData["memberSince"] as? String,
                   let date = ISO8601DateFormatter().date(from: memberSinceStr) {
                    updatedProfile.memberSince = date
                } else if let ts = existingData["memberSince"] as? Timestamp {
                    updatedProfile.memberSince = ts.dateValue()
                }
            }
        } else {
            // El documento es nuevo: incluir memberSince y completedSessionsCount (requeridos por isValidUser)
            let creationDate = auth.currentUser?.metadata.creationDate ?? updatedProfile.memberSince
            updatedProfile.memberSince = creationDate
            updatedProfile.completedSessionsCount = 0
            
            dict["completedSessionsCount"] = 0
            dict["memberSince"] = ISO8601DateFormatter().string(from: creationDate)
        }
        
        try await userDocRef.setData(dict, merge: true)
        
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
        
        // 1. Verificar si el inicio de sesión es reciente (máximo 5 minutos = 300 s)
        // Si ha pasado más tiempo, lanzar error de reautenticación antes de tocar ningún dato
        if let lastSignIn = user.metadata.lastSignInDate {
            if Date().timeIntervalSince(lastSignIn) > 300 {
                throw AppError.requiresRecentLogin
            }
        } else {
            throw AppError.requiresRecentLogin
        }
        
        // 2. Borrar subcolecciones de Firestore acumulando fallos
        var deletionErrors: [String] = []
        let subcollections = ["weights", "plans", "sessions", "activeSession"]
        
        for subcollection in subcollections {
            do {
                let snapshot = try await db.collection("users").document(uid).collection(subcollection).getDocuments()
                for doc in snapshot.documents {
                    try await doc.reference.delete()
                }
            } catch {
                #if DEBUG
                print("Error al borrar subcolección \(subcollection) en users/\(uid): \(error.localizedDescription)")
                #endif
                deletionErrors.append("\(subcollection): \(error.localizedDescription)")
            }
        }
        
        // Si alguna subcolección falló, detener inmediatamente sin borrar el documento raíz ni el usuario
        guard deletionErrors.isEmpty else {
            let combined = deletionErrors.joined(separator: "; ")
            throw AppError.accountDeletionFailed(combined)
        }
        
        // 3. Borrar documento raíz del usuario en Firestore solo si las subcolecciones se borraron con éxito
        do {
            try await db.collection("users").document(uid).delete()
        } catch {
            #if DEBUG
            print("Error al borrar documento raíz de users/\(uid): \(error.localizedDescription)")
            #endif
            throw AppError.accountDeletionFailed("documento de usuario: \(error.localizedDescription)")
        }
        
        // 4. Borrar usuario en FirebaseAuth (operación crítica de credenciales)
        do {
            try await user.delete()
        } catch {
            #if DEBUG
            print("Error al eliminar usuario en FirebaseAuth: \(error.localizedDescription)")
            #endif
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
