import Foundation
import SwiftData

protocol WorksheetRepositoryProtocol {
    func fetchTemplates(levelCode: String) throws -> [WorksheetTemplate]
    func nextTemplate(for student: StudentProfile) throws -> WorksheetTemplate?
    func fetchKanjiReference(_ character: String) throws -> KanjiReference?
}

final class SwiftDataWorksheetRepository: WorksheetRepositoryProtocol {
    private let context: ModelContext
    private let attemptRepository: AttemptRepositoryProtocol

    init(context: ModelContext, attemptRepository: AttemptRepositoryProtocol) {
        self.context = context
        self.attemptRepository = attemptRepository
    }

    func fetchTemplates(levelCode: String) throws -> [WorksheetTemplate] {
        let descriptor = FetchDescriptor<WorksheetTemplate>(
            predicate: #Predicate { $0.levelCode == levelCode },
            sortBy: [SortDescriptor(\.sequenceInLevel)]
        )
        return try context.fetch(descriptor)
    }

    /// First template in the student's current level with no non-in-progress
    /// attempt yet. Mastery-based progression (docs/curriculum) means this
    /// doesn't consider grade or age — only what this student has completed.
    func nextTemplate(for student: StudentProfile) throws -> WorksheetTemplate? {
        let templates = try fetchTemplates(levelCode: student.currentLevelCode)
        let priorAttempts = try attemptRepository.fetchAttempts(studentID: student.id, levelCode: student.currentLevelCode)
        let completedTemplateIDs = Set(priorAttempts.filter { $0.status != .inProgress }.map(\.templateID))
        return templates.first { !completedTemplateIDs.contains($0.id) }
    }

    func fetchKanjiReference(_ character: String) throws -> KanjiReference? {
        let descriptor = FetchDescriptor<KanjiReference>(predicate: #Predicate { $0.character == character })
        return try context.fetch(descriptor).first
    }
}
