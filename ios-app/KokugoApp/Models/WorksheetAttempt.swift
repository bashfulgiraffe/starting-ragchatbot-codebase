import Foundation
import SwiftData

enum AttemptStatus: String, Codable {
    case inProgress = "in_progress"
    case pendingReview = "pending_review"
    case needsTeacher = "needs_teacher"
    case approved
    case returned
}

struct TaskResponse: Codable, Hashable {
    var taskID: String
    var answerText: String?
    var selectedChoice: String?
    var matchSelections: [MatchPair]?
    var isCorrect: Bool?
    var strokeCaptureID: UUID?
}

/// Append-only once submitted: a resubmission creates a new attempt rather
/// than mutating this one, which is what keeps future multi-device sync
/// (see docs/architecture decision on CloudKit-friendly design) conflict-free.
@Model
final class WorksheetAttempt {
    @Attribute(.unique) var id: UUID
    var studentID: UUID
    var templateID: UUID
    var levelCode: String
    var startedAt: Date
    var submittedAt: Date?
    var taskResponses: [TaskResponse]
    var autoScore: Double?
    var status: AttemptStatus

    init(
        id: UUID = UUID(),
        studentID: UUID,
        templateID: UUID,
        levelCode: String,
        startedAt: Date = .now,
        submittedAt: Date? = nil,
        taskResponses: [TaskResponse] = [],
        autoScore: Double? = nil,
        status: AttemptStatus = .inProgress
    ) {
        self.id = id
        self.studentID = studentID
        self.templateID = templateID
        self.levelCode = levelCode
        self.startedAt = startedAt
        self.submittedAt = submittedAt
        self.taskResponses = taskResponses
        self.autoScore = autoScore
        self.status = status
    }
}
