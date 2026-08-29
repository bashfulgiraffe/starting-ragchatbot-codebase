import Foundation
import SwiftData

protocol AttemptRepositoryProtocol {
    func fetchAttempts(studentID: UUID, levelCode: String) throws -> [WorksheetAttempt]
    func fetchAttemptsNeedingReview() throws -> [WorksheetAttempt]
    func startAttempt(studentID: UUID, template: WorksheetTemplate) throws -> WorksheetAttempt
    func submit(_ attempt: WorksheetAttempt, responses: [TaskResponse], autoScore: Double, needsTeacher: Bool) throws
}

final class SwiftDataAttemptRepository: AttemptRepositoryProtocol {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchAttempts(studentID: UUID, levelCode: String) throws -> [WorksheetAttempt] {
        let descriptor = FetchDescriptor<WorksheetAttempt>(
            predicate: #Predicate { $0.studentID == studentID && $0.levelCode == levelCode },
            sortBy: [SortDescriptor(\.startedAt)]
        )
        return try context.fetch(descriptor)
    }

    /// Filtered in-memory rather than via #Predicate on the status enum —
    /// keeps this readable and the per-device attempt count is small enough
    /// that it doesn't matter.
    func fetchAttemptsNeedingReview() throws -> [WorksheetAttempt] {
        let all = try context.fetch(FetchDescriptor<WorksheetAttempt>(sortBy: [SortDescriptor(\.submittedAt)]))
        return all.filter { $0.status == .pendingReview || $0.status == .needsTeacher }
    }

    func startAttempt(studentID: UUID, template: WorksheetTemplate) throws -> WorksheetAttempt {
        let attempt = WorksheetAttempt(studentID: studentID, templateID: template.id, levelCode: template.levelCode)
        context.insert(attempt)
        try context.save()
        return attempt
    }

    func submit(_ attempt: WorksheetAttempt, responses: [TaskResponse], autoScore: Double, needsTeacher: Bool) throws {
        attempt.taskResponses = responses
        attempt.autoScore = autoScore
        attempt.submittedAt = .now
        attempt.status = needsTeacher ? .needsTeacher : .pendingReview
        try context.save()
    }
}
