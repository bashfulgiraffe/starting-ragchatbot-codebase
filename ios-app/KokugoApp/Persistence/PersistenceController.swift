import Foundation
import SwiftData

enum PersistenceController {
    static let schema = Schema([
        Level.self,
        TeacherProfile.self,
        StudentProfile.self,
        WorksheetTemplate.self,
        WorksheetAttempt.self,
        StrokeCapture.self,
        MarkingRecord.self,
        ProgressionEvent.self,
        KanjiReference.self
    ])

    /// Local-only store, no CloudKit mirroring (see docs/architecture: fully
    /// local, single shared iPad for v1). Models still follow CloudKit-friendly
    /// conventions (UUID keys, append-only attempts) so this can grow into a
    /// CloudKit-backed configuration later without a data-layer rewrite.
    static func makeContainer() -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            let container = try ModelContainer(for: schema, configurations: [configuration])
            let context = ModelContext(container)
            SeedDataLoader.seedIfNeeded(context: context)
            return container
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    /// Raw PKDrawing ink and audio clips live here as plain files, referenced
    /// by filename from StrokeCapture — kept out of the SwiftData store so the
    /// database itself stays small as ink accumulates.
    static var inkDirectory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let dir = base.appendingPathComponent("Ink", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }
}
