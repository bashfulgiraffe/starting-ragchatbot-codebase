import Foundation
import SwiftData

enum Verdict: String, Codable {
    case correct
    case needsWork = "needs_work"
    case overridden
}

struct TaskVerdict: Codable, Hashable {
    var taskID: String
    var verdict: Verdict
}

@Model
final class MarkingRecord {
    @Attribute(.unique) var id: UUID
    var attemptID: UUID
    var teacherProfileID: UUID
    var markedAt: Date
    var taskVerdicts: [TaskVerdict]
    var note: String?

    init(
        id: UUID = UUID(),
        attemptID: UUID,
        teacherProfileID: UUID,
        markedAt: Date = .now,
        taskVerdicts: [TaskVerdict] = [],
        note: String? = nil
    ) {
        self.id = id
        self.attemptID = attemptID
        self.teacherProfileID = teacherProfileID
        self.markedAt = markedAt
        self.taskVerdicts = taskVerdicts
        self.note = note
    }
}
