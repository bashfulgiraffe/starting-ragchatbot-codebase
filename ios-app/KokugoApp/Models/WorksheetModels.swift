import Foundation
import SwiftData

enum TaskType: String, Codable {
    case traceStroke = "trace_stroke"
    case match
    case fillBlank = "fill_blank"
    case multipleChoice = "multiple_choice"
    case passageQuestion = "passage_question"
    case freeText = "free_text"
}

struct MatchPair: Codable, Hashable {
    var left: String
    var right: String
}

/// One task within a worksheet. Fields are a superset across task types;
/// only the fields relevant to `type` are populated (see docs/architecture
/// worksheet rendering table for the type -> field mapping).
struct WorksheetTask: Codable, Identifiable, Hashable {
    var id: String
    var type: TaskType
    var prompt: String

    // trace_stroke
    var character: String?

    // match
    var matchPairs: [MatchPair]?

    // fill_blank
    var sentenceTemplate: String?   // e.g. "わたし＿がっこうへいきます。" with ＿ as blank marker
    var wordBank: [String]?

    // multiple_choice
    var choices: [String]?

    // multiple_choice / fill_blank
    var correctAnswer: String?

    // passage_question
    var passageText: String?
    var questionPrompt: String?

    // free_text
    var allowsHandwriting: Bool?
}

/// A single leveled worksheet. `tasks` is stored as a Codable array —
/// SwiftData persists Codable value-type arrays directly as an attribute.
@Model
final class WorksheetTemplate {
    @Attribute(.unique) var id: UUID
    var levelCode: String
    var sequenceInLevel: Int
    var title: String
    var tasks: [WorksheetTask]
    var contentPackID: String?

    init(
        id: UUID = UUID(),
        levelCode: String,
        sequenceInLevel: Int,
        title: String,
        tasks: [WorksheetTask],
        contentPackID: String? = nil
    ) {
        self.id = id
        self.levelCode = levelCode
        self.sequenceInLevel = sequenceInLevel
        self.title = title
        self.tasks = tasks
        self.contentPackID = contentPackID
    }
}
