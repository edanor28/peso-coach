import Foundation

/// Serie individual dentro de un ejercicio (guia-diseño.md §3 SetRow).
struct WorkoutSet: Identifiable, Codable, Equatable {
    var id: String
    var setNumber: Int
    var targetKilos: Double
    var targetReps: Int
    var actualKilos: Double?
    var actualReps: Int?
    var isCompleted: Bool
    var restSeconds: Int
    
    init(
        id: String = UUID().uuidString,
        setNumber: Int,
        targetKilos: Double,
        targetReps: Int,
        actualKilos: Double? = nil,
        actualReps: Int? = nil,
        isCompleted: Bool = false,
        restSeconds: Int = 90
    ) {
        self.id = id
        self.setNumber = setNumber
        self.targetKilos = targetKilos
        self.targetReps = targetReps
        self.actualKilos = actualKilos ?? targetKilos
        self.actualReps = actualReps ?? targetReps
        self.isCompleted = isCompleted
        self.restSeconds = restSeconds
    }
    
    init(
        id: String = UUID().uuidString,
        setNumber: Int,
        targetKilos: Double,
        targetReps: Int,
        actualKilos: Double? = nil,
        actualReps: Int? = nil,
        restSeconds: Int,
        isCompleted: Bool = false
    ) {
        self.id = id
        self.setNumber = setNumber
        self.targetKilos = targetKilos
        self.targetReps = targetReps
        self.actualKilos = actualKilos ?? targetKilos
        self.actualReps = actualReps ?? targetReps
        self.isCompleted = isCompleted
        self.restSeconds = restSeconds
    }
}
