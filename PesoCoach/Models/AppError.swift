import Foundation

/// Errores tipados de la aplicación según CONVENCIONES.md §3 y arquitectura MVVM.
/// Proporciona descripciones claras y amigables en español para la interfaz de usuario.
enum AppError: LocalizedError, Equatable, Identifiable {
    // MARK: - Autenticación
    case invalidCredentials
    case userNotFound
    case emailAlreadyInUse
    case weakPassword
    case unauthenticated
    case requiresRecentLogin
    
    // MARK: - Plan de Entrenamiento
    case planNotFound
    case planGenerationFailed(String)
    
    // MARK: - Sesión de Entrenamiento
    case noActiveSession
    case sessionSaveFailed
    
    // MARK: - Red y Conectividad
    case networkUnavailable
    case serverError(String)
    case unauthorized
    
    // MARK: - Datos y RGPD
    case accountDeletionFailed(String)
    case dataExportFailed
    
    // MARK: - Genérico
    case unknown(String)
    
    var id: String {
        errorDescription ?? UUID().uuidString
    }
    
    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "El correo o la contraseña son incorrectos. Por favor, revísalos."
        case .userNotFound:
            return "No encontramos ninguna cuenta con este correo electrónico."
        case .emailAlreadyInUse:
            return "Ya existe una cuenta registrada con este correo electrónico."
        case .weakPassword:
            return "La contraseña debe tener al menos 8 caracteres."
        case .unauthenticated:
            return "Tu sesión ha expirado o no estás autenticado. Inicia sesión de nuevo."
        case .requiresRecentLogin:
            return "Por seguridad, vuelve a iniciar sesión antes de realizar esta operación."
        case .planNotFound:
            return "No pudimos encontrar tu plan de entrenamiento."
        case .planGenerationFailed(let detail):
            return "No pudimos generar tu plan de entrenamiento: \(detail)"
        case .noActiveSession:
            return "No hay ninguna sesión de entrenamiento activa en este momento."
        case .sessionSaveFailed:
            return "Hubo un problema al guardar el entrenamiento en tu historial."
        case .networkUnavailable:
            return "No hay conexión a internet. Revisa tu red y vuelve a intentarlo."
        case .serverError(let detail):
            return "Error en el servidor: \(detail)"
        case .unauthorized:
            return "No tienes permiso para realizar esta acción."
        case .accountDeletionFailed(let detail):
            return "No pudimos eliminar la cuenta: \(detail)"
        case .dataExportFailed:
            return "No pudimos exportar tus datos personales. Por favor, inténtalo más tarde."
        case .unknown(let message):
            return message
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .invalidCredentials:
            return "Comprueba que hayas escrito correctamente el correo y la contraseña."
        case .networkUnavailable:
            return "Comprueba la conexión wifi o de datos móviles de tu dispositivo."
        case .requiresRecentLogin:
            return "Cierra sesión e inicia sesión de nuevo antes de eliminar tu cuenta."
        case .planGenerationFailed:
            return "Pulsa reintentar para volver a solicitar la rutina a la IA."
        default:
            return nil
        }
    }
    
    /// Subtítulo honesto y comprensible para la pantalla de error al generar el plan (Pantalla 15).
    var planErrorSubtitle: String {
        switch self {
        case .networkUnavailable:
            return "Parece que se ha cortado la conexión. Tus datos están a salvo."
        case .unauthorized:
            return "No hemos podido guardar tu plan. Inténtalo de nuevo en unos minutos."
        default:
            return "No hemos podido crear tu plan. Inténtalo de nuevo."
        }
    }
    
    /// Convierte cualquier Error en un AppError tipado con mensaje comprensible.
    static func from(_ error: Error) -> AppError {
        if let appErr = error as? AppError {
            return appErr
        }
        let nsError = error as NSError
        // Mapeo de errores de Firebase Auth
        if nsError.domain == "FIRAuthErrorDomain" {
            switch nsError.code {
            case 17009, 17004: // wrong password, invalid credential
                return .invalidCredentials
            case 17011: // user not found
                return .userNotFound
            case 17007: // email already in use
                return .emailAlreadyInUse
            case 17026: // weak password
                return .weakPassword
            case 17014: // requires recent login
                return .requiresRecentLogin
            case 17020: // network error
                return .networkUnavailable
            default:
                return .unknown(nsError.localizedDescription)
            }
        }
        // Mapeo de errores de Cloud Firestore
        if nsError.domain == "FIRFirestoreErrorDomain" {
            switch nsError.code {
            case 7: // Permission Denied
                return .unauthorized
            case 14, 4: // Unavailable, Deadline Exceeded
                return .networkUnavailable
            default:
                break
            }
        }
        // Mapeo de errores de Cloud Functions
        if nsError.domain == "FIRFunctionsErrorDomain" {
            switch nsError.code {
            case 7: // Permission Denied
                return .unauthorized
            case 14, 4: // Unavailable, Deadline Exceeded
                return .networkUnavailable
            default:
                break
            }
        }
        if nsError.domain == NSURLErrorDomain {
            if nsError.code == NSURLErrorNotConnectedToInternet || nsError.code == NSURLErrorTimedOut {
                return .networkUnavailable
            }
        }
        return .unknown(error.localizedDescription)
    }
}
