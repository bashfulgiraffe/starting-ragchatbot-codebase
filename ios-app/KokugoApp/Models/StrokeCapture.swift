import Foundation
import SwiftData

/// Raw PKDrawing data lives on disk (see PersistenceController.inkDirectory),
/// not inlined into the SwiftData store, to keep the database small as ink
/// accumulates over years of use.
@Model
final class StrokeCapture {
    @Attribute(.unique) var id: UUID
    var attemptID: UUID
    var taskID: String
    var character: String
    var inkFileName: String
    var strokeCount: Int
    var referenceStrokeCount: Int
    var strokeCountMatch: Bool
    var orderMatch: Bool
    var averageDirectionDeviationDegrees: Double
    var confidence: Double
    var capturedAt: Date

    init(
        id: UUID = UUID(),
        attemptID: UUID,
        taskID: String,
        character: String,
        inkFileName: String,
        strokeCount: Int,
        referenceStrokeCount: Int,
        strokeCountMatch: Bool,
        orderMatch: Bool,
        averageDirectionDeviationDegrees: Double,
        confidence: Double,
        capturedAt: Date = .now
    ) {
        self.id = id
        self.attemptID = attemptID
        self.taskID = taskID
        self.character = character
        self.inkFileName = inkFileName
        self.strokeCount = strokeCount
        self.referenceStrokeCount = referenceStrokeCount
        self.strokeCountMatch = strokeCountMatch
        self.orderMatch = orderMatch
        self.averageDirectionDeviationDegrees = averageDirectionDeviationDegrees
        self.confidence = confidence
        self.capturedAt = capturedAt
    }

    /// Matches the "borderline -> teacher queue" split from the architecture doc.
    var needsTeacherReview: Bool {
        confidence < 0.85
    }
}
