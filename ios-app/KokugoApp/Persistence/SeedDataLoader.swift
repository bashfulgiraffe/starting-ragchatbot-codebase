import Foundation
import SwiftData

/// Loads the bundled default curriculum (docs/curriculum: levels 7A-D) into
/// the local store on first launch. Idempotent: safe to call on every launch,
/// only inserts records that don't already exist.
enum SeedDataLoader {
    static func seedIfNeeded(context: ModelContext) {
        seedLevels(context: context)
        seedKanji(context: context)
        seedWorksheets(named: "worksheets_6A", context: context)
        seedWorksheets(named: "worksheets_A", context: context)
        try? context.save()
    }

    private static func seedLevels(context: ModelContext) {
        let existing = (try? context.fetch(FetchDescriptor<Level>())) ?? []
        guard existing.isEmpty else { return }
        guard let seeds: [LevelSeed] = decode("levels") else { return }
        for seed in seeds {
            context.insert(Level(
                code: seed.code,
                sequenceOrder: seed.sequenceOrder,
                displayName: seed.displayName,
                newKanjiCount: seed.newKanjiCount,
                cumulativeKanjiCount: seed.cumulativeKanjiCount
            ))
        }
    }

    private static func seedKanji(context: ModelContext) {
        guard let seeds: [KanjiSeed] = decode("kanji_reference") else { return }
        for seed in seeds {
            let targetCharacter = seed.character
            let descriptor = FetchDescriptor<KanjiReference>(
                predicate: #Predicate { $0.character == targetCharacter }
            )
            let alreadyExists = (try? context.fetch(descriptor).isEmpty == false) ?? false
            if alreadyExists { continue }
            context.insert(KanjiReference(
                character: seed.character,
                strokePathsSVG: seed.strokePathsSVG,
                grade: seed.grade,
                kunReadings: seed.kunReadings,
                onReadings: seed.onReadings,
                exampleWords: seed.exampleWords
            ))
        }
    }

    private static func seedWorksheets(named resource: String, context: ModelContext) {
        guard let seeds: [WorksheetTemplateSeed] = decode(resource) else { return }
        for seed in seeds {
            guard let templateID = UUID(uuidString: seed.id) else { continue }
            let descriptor = FetchDescriptor<WorksheetTemplate>(
                predicate: #Predicate { $0.id == templateID }
            )
            let alreadyExists = (try? context.fetch(descriptor).isEmpty == false) ?? false
            if alreadyExists { continue }
            context.insert(WorksheetTemplate(
                id: templateID,
                levelCode: seed.levelCode,
                sequenceInLevel: seed.sequenceInLevel,
                title: seed.title,
                tasks: seed.tasks
            ))
        }
    }

    private static func decode<T: Decodable>(_ resource: String) -> T? {
        guard let url = Bundle.main.url(forResource: resource, withExtension: "json", subdirectory: "SeedContent") else {
            return nil
        }
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
}

private struct LevelSeed: Codable {
    var code: String
    var sequenceOrder: Int
    var displayName: String
    var newKanjiCount: Int
    var cumulativeKanjiCount: Int
}

private struct KanjiSeed: Codable {
    var character: String
    var strokePathsSVG: [String]
    var grade: Int
    var kunReadings: [String]
    var onReadings: [String]
    var exampleWords: [String]
}

private struct WorksheetTemplateSeed: Codable {
    var id: String
    var levelCode: String
    var sequenceInLevel: Int
    var title: String
    var tasks: [WorksheetTask]
}
