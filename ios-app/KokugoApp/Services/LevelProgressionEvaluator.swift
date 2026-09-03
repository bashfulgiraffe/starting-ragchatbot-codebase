import Foundation
import SwiftData

/// Runs after a worksheet is submitted to check whether a student has just
/// finished every worksheet in their current level with enough accuracy to
/// be flagged for teacher approval (docs/curriculum: 90%+ accuracy
/// threshold). This only ever creates the flag -- advancing the student's
/// level still requires `MarkingRepository.approve`, since progression is
/// teacher-approved, never automatic.
struct LevelProgressionEvaluator {
    static let accuracyThreshold = 0.9

    private let context: ModelContext
    private let worksheetRepository: WorksheetRepositoryProtocol
    private let attemptRepository: AttemptRepositoryProtocol
    private let markingRepository: MarkingRepositoryProtocol

    init(context: ModelContext) {
        self.context = context
        let attemptRepository = SwiftDataAttemptRepository(context: context)
        self.attemptRepository = attemptRepository
        self.worksheetRepository = SwiftDataWorksheetRepository(context: context, attemptRepository: attemptRepository)
        self.markingRepository = SwiftDataMarkingRepository(context: context)
    }

    @discardableResult
    func evaluateAfterSubmission(studentID: UUID) throws -> ProgressionEvent? {
        let studentDescriptor = FetchDescriptor<StudentProfile>(predicate: #Predicate { $0.id == studentID })
        guard let student = try context.fetch(studentDescriptor).first else { return nil }

        // Still worksheets left in this level -- nothing to evaluate yet.
        guard try worksheetRepository.nextTemplate(for: student) == nil else { return nil }

        let attempts = try attemptRepository.fetchAttempts(studentID: studentID, levelCode: student.currentLevelCode)
        let scored = attempts.compactMap(\.autoScore)
        guard !scored.isEmpty else { return nil }

        let averageScore = scored.reduce(0, +) / Double(scored.count)
        guard averageScore >= Self.accuracyThreshold else { return nil }

        // Don't create a second pending flag for a level already flagged.
        let alreadyFlagged = try markingRepository.fetchPendingProgressionEvents()
            .contains { $0.studentID == studentID && $0.fromLevelCode == student.currentLevelCode }
        guard !alreadyFlagged else { return nil }

        guard let nextLevelCode = try nextLevelCode(after: student.currentLevelCode) else { return nil }

        return try markingRepository.flagReadyToAdvance(
            studentID: studentID,
            fromLevelCode: student.currentLevelCode,
            toLevelCode: nextLevelCode
        )
    }

    private func nextLevelCode(after levelCode: String) throws -> String? {
        let levels = try context.fetch(FetchDescriptor<Level>(sortBy: [SortDescriptor(\.sequenceOrder)]))
        guard let index = levels.firstIndex(where: { $0.code == levelCode }), index + 1 < levels.count else {
            return nil
        }
        return levels[index + 1].code
    }
}
