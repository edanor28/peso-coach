import Foundation
import Observation
import FirebaseAuth
import FirebaseFirestore
import FirebaseFunctions

/// Implementación real de PlanServiceProtocol respaldada por Cloud Firestore y Cloud Functions con Gemini (Hito 2).
@MainActor
@Observable
final class FirestorePlanService: PlanServiceProtocol {
    var currentPlan: WorkoutPlan?
    var isGenerating: Bool = false
    
    private let db = Firestore.firestore()
    private let functions = Functions.functions(region: "europe-west1")
    nonisolated(unsafe) private var planListener: ListenerRegistration?
    
    init() {
        startObservingCurrentPlan()
    }
    
    deinit {
        planListener?.remove()
    }
    
    // MARK: - Sincronización en tiempo real
    
    func reset() {
        planListener?.remove()
        planListener = nil
        self.currentPlan = nil
    }
    
    func startObserving(userId: String) {
        planListener?.remove()
        planListener = db.collection("users").document(userId).addSnapshotListener { [weak self] snapshot, error in
            guard let self = self, let data = snapshot?.data(), let planId = data["currentPlanId"] as? String else {
                return
            }
            
            Task { @MainActor in
                await self.loadPlan(planId: planId, userId: userId)
            }
        }
    }
    
    func startObservingCurrentPlan() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        startObserving(userId: uid)
    }
    
    private func loadPlan(planId: String, userId: String) async {
        do {
            let docSnapshot = try await db.collection("users")
                .document(userId)
                .collection("plans")
                .document(planId)
                .getDocument()
            
            if docSnapshot.exists, let data = docSnapshot.data() {
                let sanitizedData = data.sanitizingFirestoreTypes()
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                let jsonData = try JSONSerialization.data(withJSONObject: sanitizedData)
                let plan = try decoder.decode(WorkoutPlan.self, from: jsonData)
                self.currentPlan = plan
            }
        } catch {
            #if DEBUG
            print("Aviso al decodificar plan observado: \(error.localizedDescription)")
            #endif
        }
    }
    
    // MARK: - PlanServiceProtocol
    
    func fetchPlan() async throws -> WorkoutPlan {
        if let current = currentPlan {
            return current
        }
        
        guard let uid = Auth.auth().currentUser?.uid else {
            return WorkoutPlan.mockWeekPlan
        }
        
        let userDoc = try await db.collection("users").document(uid).getDocument()
        if let data = userDoc.data(), let planId = data["currentPlanId"] as? String {
            let planDoc = try await db.collection("users")
                .document(uid)
                .collection("plans")
                .document(planId)
                .getDocument()
            
            if planDoc.exists, let planData = planDoc.data() {
                let sanitizedData = planData.sanitizingFirestoreTypes()
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                let jsonData = try JSONSerialization.data(withJSONObject: sanitizedData)
                let plan = try decoder.decode(WorkoutPlan.self, from: jsonData)
                self.currentPlan = plan
                return plan
            }
        }
        
        let defaultPlan = WorkoutPlan.mockWeekPlan
        self.currentPlan = defaultPlan
        return defaultPlan
    }
    
    func regeneratePlan(profile: UserProfile) async throws -> WorkoutPlan {
        self.isGenerating = true
        defer { self.isGenerating = false }
        
        guard let uid = Auth.auth().currentUser?.uid else {
            throw AppError.unauthenticated
        }
        
        do {
            let payload: [String: Any] = [
                "userProfile": [
                    "primaryGoal": profile.primaryGoal.rawValue,
                    "experienceLevel": profile.experienceLevel.rawValue,
                    "currentWeight": profile.currentWeight,
                    "targetWeight": profile.targetWeight,
                    "heightCm": profile.heightCm,
                    "age": profile.age,
                    "daysPerWeek": profile.daysPerWeek,
                    "availableEquipment": profile.availableEquipment,
                    "trainingEnvironment": profile.trainingEnvironment.rawValue,
                    "isSilentMode": profile.isSilentMode
                ]
            ]
            
            let callable = functions.httpsCallable("generateWorkoutPlan")
            let result = try await callable.call(payload)
            
            guard let responseData = result.data as? [String: Any],
                  let planDict = responseData["plan"] as? [String: Any] else {
                throw AppError.planGenerationFailed("La respuesta del servidor no contiene un plan válido.")
            }
            
            let sanitizedDict = planDict.sanitizingFirestoreTypes()
            let jsonData = try JSONSerialization.data(withJSONObject: sanitizedDict)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let plan = try decoder.decode(WorkoutPlan.self, from: jsonData)
            
            self.currentPlan = plan
            return plan
        } catch {
            #if DEBUG
            let nsErr = error as NSError
            print("[FirestorePlanService.regeneratePlan] Aviso: Cloud Functions no disponible (\(nsErr.domain) code \(nsErr.code): \(error.localizedDescription)). Activando generador algorítmico adaptativo local.")
            #endif
            
            // 2. Resiliencia Offline-First: Generación algorítmica local adaptada al perfil del usuario
            let fallbackPlan = WorkoutPlan.generateCustomPlan(for: profile, variant: 0)
            self.currentPlan = fallbackPlan
            
            // 3. Persistir en Firestore bajo users/{uid}/plans/{planId} y actualizar puntero currentPlanId
            await savePlanToFirestore(plan: fallbackPlan, userId: uid)
            
            return fallbackPlan
        }
    }
    
    private func savePlanToFirestore(plan: WorkoutPlan, userId: String) async {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(plan)
            guard let dict = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { return }
            
            try await db.collection("users")
                .document(userId)
                .collection("plans")
                .document(plan.id)
                .setData(dict)
            
            let nowIso = ISO8601DateFormatter().string(from: Date())
            try await db.collection("users")
                .document(userId)
                .setData([
                    "currentPlanId": plan.id,
                    "updatedAt": nowIso
                ], merge: true)
        } catch {
            #if DEBUG
            let nsErr = error as NSError
            print("[FirestorePlanService.regeneratePlan] Error al generar plan: domain=\(nsErr.domain) code=\(nsErr.code) userInfo=\(nsErr.userInfo)")
            print("[FirestorePlanService] Aviso al persistir plan fallback en Firestore (modo offline): \(error.localizedDescription)")
            #endif
        }
    }
}

// MARK: - Saneamiento de tipos Firestore para JSONSerialization

extension Dictionary where Key == String, Value == Any {
    /// Convierte recursivamente cualquier Timestamp de Firestore a String ISO8601
    /// para evitar excepciones en NSJSONSerialization dataWithJSONObject.
    func sanitizingFirestoreTypes() -> [String: Any] {
        var result = [String: Any]()
        let isoFormatter = ISO8601DateFormatter()
        for (key, value) in self {
            if let timestamp = value as? Timestamp {
                result[key] = isoFormatter.string(from: timestamp.dateValue())
            } else if let nestedDict = value as? [String: Any] {
                result[key] = nestedDict.sanitizingFirestoreTypes()
            } else if let array = value as? [Any] {
                result[key] = array.map { element -> Any in
                    if let ts = element as? Timestamp {
                        return isoFormatter.string(from: ts.dateValue())
                    } else if let nd = element as? [String: Any] {
                        return nd.sanitizingFirestoreTypes()
                    }
                    return element
                }
            } else {
                result[key] = value
            }
        }
        return result
    }
}
