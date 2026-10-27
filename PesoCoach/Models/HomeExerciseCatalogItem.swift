import Foundation
import FirebaseFirestore

public struct HomeExerciseCatalogItem: Identifiable, Codable, Equatable, Hashable {
    @DocumentID public var id: String?
    public let displayName: String
    public let category: ExerciseCategory
    public let homeEquipment: HomeEquipment
    public let isSilentApartmentFriendly: Bool
    public let primaryMuscle: String
    public let cameraAngle: CameraAngle
    public let videoStoragePath: String
    public let posterStoragePath: String
    public let technicalCues: [String]
    
    public var exerciseId: String {
        id ?? ""
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case displayName
        case category
        case homeEquipment
        case isSilentApartmentFriendly
        case primaryMuscle
        case cameraAngle
        case videoStoragePath
        case posterStoragePath
        case technicalCues
    }
    
    public init(
        id: String,
        displayName: String,
        category: ExerciseCategory,
        homeEquipment: HomeEquipment,
        isSilentApartmentFriendly: Bool,
        primaryMuscle: String,
        cameraAngle: CameraAngle,
        videoStoragePath: String,
        posterStoragePath: String,
        technicalCues: [String]
    ) {
        self.id = id
        self.displayName = displayName
        self.category = category
        self.homeEquipment = homeEquipment
        self.isSilentApartmentFriendly = isSilentApartmentFriendly
        self.primaryMuscle = primaryMuscle
        self.cameraAngle = cameraAngle
        self.videoStoragePath = videoStoragePath
        self.posterStoragePath = posterStoragePath
        self.technicalCues = technicalCues
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(String.self, forKey: .id)
        self.displayName = try container.decode(String.self, forKey: .displayName)
        self.category = try container.decode(ExerciseCategory.self, forKey: .category)
        self.homeEquipment = try container.decode(HomeEquipment.self, forKey: .homeEquipment)
        self.isSilentApartmentFriendly = try container.decode(Bool.self, forKey: .isSilentApartmentFriendly)
        self.primaryMuscle = try container.decode(String.self, forKey: .primaryMuscle)
        self.cameraAngle = try container.decode(CameraAngle.self, forKey: .cameraAngle)
        self.videoStoragePath = try container.decode(String.self, forKey: .videoStoragePath)
        self.posterStoragePath = try container.decode(String.self, forKey: .posterStoragePath)
        self.technicalCues = try container.decode([String].self, forKey: .technicalCues)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(id, forKey: .id)
        try container.encode(displayName, forKey: .displayName)
        try container.encode(category, forKey: .category)
        try container.encode(homeEquipment, forKey: .homeEquipment)
        try container.encode(isSilentApartmentFriendly, forKey: .isSilentApartmentFriendly)
        try container.encode(primaryMuscle, forKey: .primaryMuscle)
        try container.encode(cameraAngle, forKey: .cameraAngle)
        try container.encode(videoStoragePath, forKey: .videoStoragePath)
        try container.encode(posterStoragePath, forKey: .posterStoragePath)
        try container.encode(technicalCues, forKey: .technicalCues)
    }
}
