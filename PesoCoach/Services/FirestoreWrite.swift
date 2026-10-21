import Foundation

/// Resultado de una operación de escritura en Firestore con control de timeout para soporte offline.
enum WriteOutcome: Equatable {
    case synced
    case pendingSync
}

/// Helper para escrituras en Firestore con timeout resiliente offline.
enum FirestoreWrite {
    /// Ejecuta una operación de escritura en Firestore compitiendo con un temporizador de timeout.
    /// - Si la operación termina antes del timeout, devuelve `.synced`.
    /// - Si la operación no termina antes del timeout, devuelve `.pendingSync` (la escritura continúa en segundo plano y se guarda en la caché offline de Firestore).
    /// - Si la operación lanza un error antes del timeout, relanza dicho error.
    @discardableResult
    static func commit(
        timeoutSeconds: Double = 4.0,
        _ operation: @escaping @Sendable () async throws -> Void
    ) async throws -> WriteOutcome {
        let writeTask = Task {
            try await operation()
        }
        
        return try await withThrowingTaskGroup(of: WriteOutcome.self) { group in
            group.addTask {
                try await writeTask.value
                return .synced
            }
            
            group.addTask {
                let nanoseconds = UInt64(max(0.1, timeoutSeconds) * 1_000_000_000)
                do {
                    try await Task.sleep(nanoseconds: nanoseconds)
                    return .pendingSync
                } catch {
                    // Si el temporizador fue cancelado porque la escritura terminó antes
                    return .synced
                }
            }
            
            guard let first = try await group.next() else {
                return .pendingSync
            }
            group.cancelAll()
            return first
        }
    }
}

