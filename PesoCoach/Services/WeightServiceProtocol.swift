import Foundation
import Observation

/// Protocolo de gestión del historial de peso (guia-diseño.md §4 Pantallas 4 y 12).
@MainActor
protocol WeightServiceProtocol: AnyObject {
    var entries: [WeightEntry] { get }
    /// Último peso registrado en kilogramos o 0.0 si no hay entradas (0 = sin datos).
    var latestWeight: Double { get }
    var targetWeight: Double { get }
    var monthlyDifference: Double { get }
    var lastWriteWasPending: Bool { get }
    
    func fetchEntries() async throws -> [WeightEntry]
    func addEntry(weightKg: Double, date: Date, note: String?) async throws -> WeightEntry
    func reset()
    func startObserving(userId: String)
}

/// Implementación Mock de WeightService para el Hito 0.
@MainActor
@Observable
final class MockWeightService: WeightServiceProtocol {
    var entries: [WeightEntry] = []
    var targetWeight: Double = 73.0
    var lastWriteWasPending: Bool = false
    
    /// Último peso registrado en kilogramos o 0.0 si no hay entradas (0 = sin datos).
    var latestWeight: Double {
        entries.last?.weightKg ?? 0.0
    }
    
    var monthlyDifference: Double {
        guard let first = entries.first, let last = entries.last, entries.count > 1 else { return 0.0 }
        return last.weightKg - first.weightKg
    }
    
    init() {
        self.entries = WeightEntry.mockEntries
    }
    
    func fetchEntries() async throws -> [WeightEntry] {
        return entries
    }
    
    func addEntry(weightKg: Double, date: Date, note: String?) async throws -> WeightEntry {
        let calendar = Calendar.current
        if let existingIndex = entries.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: date) }) {
            var updated = entries[existingIndex]
            updated.weightKg = weightKg
            updated.date = date
            if let note = note {
                updated.note = note
            }
            entries[existingIndex] = updated
            return updated
        } else {
            let entry = WeightEntry(weightKg: weightKg, date: date, note: note)
            entries.append(entry)
            entries.sort { $0.date < $1.date }
            return entry
        }
    }
    
    func reset() {
        self.entries = []
    }
    
    func startObserving(userId: String) {
        // En modo mock, no conecta a Firestore
    }
}
