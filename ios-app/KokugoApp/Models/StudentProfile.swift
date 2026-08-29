import Foundation
import SwiftData

@Model
final class StudentProfile {
    @Attribute(.unique) var id: UUID
    var name: String
    var avatarSystemImageName: String
    var pinHash: String?
    var pinSalt: String?
    var currentLevelCode: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        avatarSystemImageName: String,
        pinHash: String? = nil,
        pinSalt: String? = nil,
        currentLevelCode: String = "7A",
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.avatarSystemImageName = avatarSystemImageName
        self.pinHash = pinHash
        self.pinSalt = pinSalt
        self.currentLevelCode = currentLevelCode
        self.createdAt = createdAt
    }
}
