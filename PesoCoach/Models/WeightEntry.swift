import Foundation

/// Registro de peso corporal (guia-diseño.md §4 Progreso y Registrar peso).
struct WeightEntry: Identifiable, Codable, Equatable {
    var id: String
    var weightKg: Double
    var date: Date
    var note: String?
    
    init(
        id: String = UUID().uuidString,
        weightKg: Double,
        date: Date,
        note: String? = nil
    ) {
        self.id = id
        self.weightKg = weightKg
        self.date = date
        self.note = note
    }
}

extension WeightEntry {
    /// Mocks de peso reales según Figma pantalla 4 (Eduardo, 78,4 kg, bajada progresiva)
    static var mockEntries: [WeightEntry] {
        let calendar = Calendar.current
        let today = Date()
        
        func daysAgo(_ days: Int, weight: Double) -> WeightEntry {
            let date = calendar.date(byAdding: .day, value: -days, to: today) ?? today
            return WeightEntry(weightKg: weight, date: date)
        }
        
        return [
            daysAgo(28, weight: 80.5),
            daysAgo(21, weight: 79.9),
            daysAgo(14, weight: 79.3),
            daysAgo(7, weight: 78.9),
            daysAgo(3, weight: 78.7),
            daysAgo(0, weight: 78.4)
        ]
    }
}
