import Foundation
import SwiftData

@Model
final class Level {
    @Attribute(.unique) var code: String
    var sequenceOrder: Int
    var displayName: String
    var newKanjiCount: Int
    var cumulativeKanjiCount: Int

    init(code: String, sequenceOrder: Int, displayName: String, newKanjiCount: Int, cumulativeKanjiCount: Int) {
        self.code = code
        self.sequenceOrder = sequenceOrder
        self.displayName = displayName
        self.newKanjiCount = newKanjiCount
        self.cumulativeKanjiCount = cumulativeKanjiCount
    }

    static let orderedCodes = [
        "7A", "6A", "5A", "4A", "3A", "2A",
        "A", "B", "C", "D"
    ]
}
