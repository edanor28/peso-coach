import Foundation

public enum ExerciseCategory: String, Codable {
    case upperPush
    case upperPull
    case lowerKneeDominant
    case lowerPosteriorChain
    case coreStability
    case cardioMetabolic
}

public enum HomeEquipment: String, Codable {
    case bodyweight
    case chair_box
    case dumbbells
    case resistance_band
    case pull_up_bar
}

public enum CameraAngle: String, Codable {
    case threeQuarter45
    case sideProfile90
    case frontOrtho
    case overhead45
}

