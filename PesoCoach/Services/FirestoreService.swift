import Foundation
import Observation
import FirebaseAuth
import FirebaseFirestore

/// Implementación real de WeightServiceProtocol respaldada por Cloud Firestore (Hito 1).
/// Almacena las mediciones en `users/{uid}/weights/{weightId}` y actualiza el documento principal.
@MainActor
@Observable
final class FirestoreService: WeightServiceProtocol {
    var entries: [WeightEntry] = []
    var targetWeight: Double = 73.0
    
    var latestWeight: Double {
        entries.last?.weightKg ?? 78.4
    }
    
    var monthlyDifference: Double {
        guard let first = entries.first, let last = entries.last, entries.count > 1 else {
            return 0.0
        }
        return last.weightKg - first.weightKg
    }
    
    private let db = Firestore.firestore()
    nonisolated(unsafe) private var weightsListener: ListenerRegistration?
    
    init() {
        startObservingWeights()
    }
    
    deinit {
        weightsListener?.remove()
    }
    
    // MARK: - Sincronización en tiempo real
    
    func reset() {
        weightsListener?.remove()
        weightsListener = nil
        self.entries = []
    }
    
    func startObserving(userId: String) {
        weightsListener?.remove()
        weightsListener = db.collection("users")
            .document(userId)
            .collection("weights")
            .order(by: "date", descending: false)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self, let documents = snapshot?.documents else { return }
                
                Task { @MainActor in
                    var loaded: [WeightEntry] = []
                    for doc in documents {
                        let data = doc.data()
                        var entryDate = Date()
                        if let ts = data["date"] as? Timestamp {
                            entryDate = ts.dateValue()
                        } else if let str = data["date"] as? String {
                            entryDate = ISO8601DateFormatter().date(from: str) ?? Date()
                        }
                        let weightKg = (data["weightKg"] as? NSNumber)?.doubleValue ?? 0.0
                        let note = data["note"] as? String
                        var entry = WeightEntry(weightKg: weightKg, date: entryDate, note: note)
                        entry.id = doc.documentID
                        loaded.append(entry)
                    }
                    self.entries = loaded
                }
            }
    }
    
    func startObservingWeights() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        startObserving(userId: uid)
    }
    
    // MARK: - WeightServiceProtocol
    
    func fetchEntries() async throws -> [WeightEntry] {
        guard let uid = Auth.auth().currentUser?.uid else {
            return entries
        }
        
        let snapshot = try await db.collection("users")
            .document(uid)
            .collection("weights")
            .order(by: "date", descending: false)
            .getDocuments()
        
        var loaded: [WeightEntry] = []
        for doc in snapshot.documents {
            let data = doc.data()
            var entryDate = Date()
            if let ts = data["date"] as? Timestamp {
                entryDate = ts.dateValue()
            } else if let str = data["date"] as? String {
                entryDate = ISO8601DateFormatter().date(from: str) ?? Date()
            }
            let weightKg = (data["weightKg"] as? NSNumber)?.doubleValue ?? 0.0
            let note = data["note"] as? String
            var entry = WeightEntry(weightKg: weightKg, date: entryDate, note: note)
            entry.id = doc.documentID
            loaded.append(entry)
        }
        self.entries = loaded
        return loaded
    }
    
    func addEntry(weightKg: Double, date: Date, note: String?) async throws -> WeightEntry {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw NSError(
                domain: "PesoCoach.Firestore",
                code: 401,
                userInfo: [NSLocalizedDescriptionKey: "No hay sesión activa para registrar el peso."]
            )
        }
        
        let calendar = Calendar.current
        let existingIndex = entries.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: date) })
        let targetId = existingIndex != nil ? entries[existingIndex!].id : UUID().uuidString
        
        var entryToSave = WeightEntry(weightKg: weightKg, date: date, note: note)
        entryToSave.id = targetId
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(entryToSave)
        guard let dict = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw NSError(domain: "PesoCoach.Serialization", code: 500)
        }
        
        // 1. Guardar o actualizar en subcolección weights con targetId
        try await db.collection("users")
            .document(uid)
            .collection("weights")
            .document(targetId)
            .setData(dict, merge: true)
        
        // 2. Actualizar campo currentWeight en el documento raíz del usuario
        try await db.collection("users").document(uid).setData([
            "currentWeight": weightKg
        ], merge: true)
        
        // 3. Actualización reactiva en memoria local (@MainActor) para reactividad instantánea
        if let idx = existingIndex {
            self.entries[idx] = entryToSave
        } else {
            self.entries.append(entryToSave)
            self.entries.sort { $0.date < $1.date }
        }
        
        return entryToSave
    }
}
