import Foundation
import SwiftData

/// A level-up is never automatic (see docs/architecture: teacher-approved
/// progression) — `systemFlaggedAt` marks when the threshold was met,
/// `approvedAt` marks when a teacher actually confirmed it.
@Model
final class ProgressionEvent {
    @Attribute(.unique) var id: UUID
    var studentID: UUID
    var fromLevelCode: String
    var toLevelCode: String
    var systemFlaggedAt: Date
    var approvedByTeacherID: UUID?
    var approvedAt: Date?
    var heldBackNote: String?

    init(
        id: UUID = UUID(),
        studentID: UUID,
        fromLevelCode: String,
        toLevelCode: String,
        systemFlaggedAt: Date = .now,
        approvedByTeacherID: UUID? = nil,
        approvedAt: Date? = nil,
        heldBackNote: String? = nil
    ) {
        self.id = id
        self.studentID = studentID
        self.fromLevelCode = fromLevelCode
        self.toLevelCode = toLevelCode
        self.systemFlaggedAt = systemFlaggedAt
        self.approvedByTeacherID = approvedByTeacherID
        self.approvedAt = approvedAt
        self.heldBackNote = heldBackNote
    }

    var isPendingApproval: Bool { approvedAt == nil && heldBackNote == nil }
}
