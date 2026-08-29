import Foundation
import SwiftData

protocol MarkingRepositoryProtocol {
    func recordMarking(attempt: WorksheetAttempt, teacherID: UUID, verdicts: [TaskVerdict], note: String?) throws
    func fetchPendingProgressionEvents() throws -> [ProgressionEvent]
    func flagReadyToAdvance(studentID: UUID, fromLevelCode: String, toLevelCode: String) throws -> ProgressionEvent
    func approve(_ event: ProgressionEvent, teacherID: UUID, student: StudentProfile) throws
    func holdBack(_ event: ProgressionEvent, note: String) throws
}

final class SwiftDataMarkingRepository: MarkingRepositoryProtocol {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func recordMarking(attempt: WorksheetAttempt, teacherID: UUID, verdicts: [TaskVerdict], note: String?) throws {
        let record = MarkingRecord(attemptID: attempt.id, teacherProfileID: teacherID, taskVerdicts: verdicts, note: note)
        context.insert(record)
        attempt.status = verdicts.contains(where: { $0.verdict == .needsWork }) ? .returned : .approved
        try context.save()
    }

    func fetchPendingProgressionEvents() throws -> [ProgressionEvent] {
        let all = try context.fetch(FetchDescriptor<ProgressionEvent>(sortBy: [SortDescriptor(\.systemFlaggedAt)]))
        return all.filter(\.isPendingApproval)
    }

    /// Called by the level-end review flow once accuracy/time thresholds are
    /// met. This only creates the flag — advancing the student's level
    /// requires `approve(_:teacherID:student:)` (teacher-approved progression,
    /// per docs/curriculum).
    func flagReadyToAdvance(studentID: UUID, fromLevelCode: String, toLevelCode: String) throws -> ProgressionEvent {
        let event = ProgressionEvent(studentID: studentID, fromLevelCode: fromLevelCode, toLevelCode: toLevelCode)
        context.insert(event)
        try context.save()
        return event
    }

    func approve(_ event: ProgressionEvent, teacherID: UUID, student: StudentProfile) throws {
        event.approvedByTeacherID = teacherID
        event.approvedAt = .now
        student.currentLevelCode = event.toLevelCode
        try context.save()
    }

    func holdBack(_ event: ProgressionEvent, note: String) throws {
        event.heldBackNote = note
        try context.save()
    }
}
