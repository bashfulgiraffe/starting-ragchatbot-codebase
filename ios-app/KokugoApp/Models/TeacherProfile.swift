import Foundation
import SwiftData

@Model
final class TeacherProfile {
    @Attribute(.unique) var id: UUID
    var name: String
    var pinHash: String
    var pinSalt: String
    var createdAt: Date

    init(id: UUID = UUID(), name: String, pinHash: String, pinSalt: String, createdAt: Date = .now) {
        self.id = id
        self.name = name
        self.pinHash = pinHash
        self.pinSalt = pinSalt
        self.createdAt = createdAt
    }
}
