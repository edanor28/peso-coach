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
    
    func startObservingWeights() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        weightsListener?.remove()
        weightsListener = db.collection("users")
            .document(uid)
            .collection("weights")
            .order(by: "date", descending: false)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self, let documents = snapshot?.documents else { return }
                
                Task { @MainActor in
                    let decoder = JSONDecoder()
                    decoder.dateDecodingStrategy = .iso8601
                    
                    var loaded: [WeightEntry] = []
                    for doc in documents {
                        do {
                            let data = doc.data()
                            let jsonData = try JSONSerialization.data(withJSONObject: data)
                            var entry = try decoder.decode(WeightEntry.self, from: jsonData)
                            entry.id = doc.documentID
                            loaded.append(entry)
                        } catch {
                            // Salta documentos malformados si los hubiera
                        }
                    }
                    self.entries = loaded
                }
            }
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
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        var loaded: [WeightEntry] = []
        for doc in snapshot.documents {
            let data = doc.data()
            let jsonData = try JSONSerialization.data(withJSONObject: data)
            var entry = try decoder.decode(WeightEntry.self, from: jsonData)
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
        
        let newEntry = WeightEntry(weightKg: weightKg, date: date, note: note)
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(newEntry)
        guard let dict = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw NSError(domain: "PesoCoach.Serialization", code: 500)
        }
        
        // 1. Guardar en subcolección weights
        let docRef = try await db.collection("users")
            .document(uid)
            .collection("weights")
            .addDocument(data: dict)
        
        var savedEntry = newEntry
        savedEntry.id = docRef.documentID
        
        // 2. Actualizar campo currentWeight en el documento raíz del usuario
        try await db.collection("users").document(uid).setData([
            "currentWeight": weightKg
        ], merge: true)
        
        // 3. Inserción inmediata en memoria local (@MainActor) para reactividad instantánea en ProgressView y ProfileView
        self.entries.append(savedEntry)
        
        return savedEntry
    }
}
