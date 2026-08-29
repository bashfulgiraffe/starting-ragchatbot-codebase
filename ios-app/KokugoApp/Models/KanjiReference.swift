import Foundation
import SwiftData

/// Stroke path data follows the KanjiVG format (CC BY-SA): each entry in
/// `strokePathsSVG` is one stroke's SVG path `d` attribute, in stroke order.
/// Seed data ships a small placeholder set for demo levels 6A/A — importing
/// the full KanjiVG dataset (github.com/KanjiVG/kanjivg) is a follow-up asset
/// task, not something to hand-author per character.
@Model
final class KanjiReference {
    @Attribute(.unique) var character: String
    var strokePathsSVG: [String]
    var grade: Int
    var kunReadings: [String]
    var onReadings: [String]
    var exampleWords: [String]

    init(
        character: String,
        strokePathsSVG: [String],
        grade: Int,
        kunReadings: [String],
        onReadings: [String],
        exampleWords: [String]
    ) {
        self.character = character
        self.strokePathsSVG = strokePathsSVG
        self.grade = grade
        self.kunReadings = kunReadings
        self.onReadings = onReadings
        self.exampleWords = exampleWords
    }
}
