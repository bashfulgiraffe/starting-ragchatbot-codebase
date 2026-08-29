import Foundation
import SwiftData
import CryptoKit

struct ContentPackManifest: Codable {
    var packID: String
    var version: String
    var minAppVersion: String
    var checksum: String
    var templates: [ContentPackTemplateSeed]
}

struct ContentPackTemplateSeed: Codable {
    var id: String
    var levelCode: String
    var sequenceInLevel: Int
    var title: String
    var tasks: [WorksheetTask]
}

enum ContentPackImportError: LocalizedError {
    case invalidFile
    case checksumMismatch
    case unsupportedAppVersion(required: String)

    var errorDescription: String? {
        switch self {
        case .invalidFile:
            return "This file isn't a valid content pack."
        case .checksumMismatch:
            return "This content pack failed its integrity check and was not imported."
        case .unsupportedAppVersion(let required):
            return "This content pack requires app version \(required) or later."
        }
    }
}

/// Imports a content pack authored outside the App Store release cycle
/// (docs/architecture: teacher-driven Files-app import, in-scope for v1).
///
/// Format for v1 is a single checksummed JSON file (`ContentPackManifest`).
/// Packaging as a proper `.kokugopack` zip (manifest + separately-updatable
/// asset files) is a follow-up once a zip dependency is added — the
/// validate/apply logic here doesn't change, only how the bytes get to
/// `importPack(from:)`.
///
/// No signature verification for v1 (no server to sign against, per
/// architecture doc) — checksum guards against a corrupted/truncated file,
/// not tampering. Add signing before distributing packs beyond your own
/// authoring.
struct ContentPackImportService {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func importPack(from url: URL) throws {
        let data = try Data(contentsOf: url)
        let manifest = try JSONDecoder().decode(ContentPackManifest.self, from: data)

        try validateChecksum(manifest: manifest)
        try validateAppVersion(manifest: manifest)

        for seed in manifest.templates {
            guard let templateID = UUID(uuidString: seed.id) else { continue }
            upsert(seed: seed, templateID: templateID, packID: manifest.packID)
        }

        // Single save at the end: if decoding or validation threw above,
        // nothing was inserted or mutated, so a bad pack can't half-apply.
        try context.save()
    }

    private func upsert(seed: ContentPackTemplateSeed, templateID: UUID, packID: String) {
        let descriptor = FetchDescriptor<WorksheetTemplate>(predicate: #Predicate { $0.id == templateID })
        if let existing = try? context.fetch(descriptor).first {
            existing.levelCode = seed.levelCode
            existing.sequenceInLevel = seed.sequenceInLevel
            existing.title = seed.title
            existing.tasks = seed.tasks
            existing.contentPackID = packID
        } else {
            context.insert(WorksheetTemplate(
                id: templateID,
                levelCode: seed.levelCode,
                sequenceInLevel: seed.sequenceInLevel,
                title: seed.title,
                tasks: seed.tasks,
                contentPackID: packID
            ))
        }
    }

    /// NOTE: hashes the re-encoded `templates` payload, which relies on
    /// Codable's field-declaration-order encoding being stable across the
    /// authoring tool and this app. Fine for packs authored by your own
    /// tooling; if that assumption ever breaks, hash the raw JSON substring
    /// instead of re-encoding.
    private func validateChecksum(manifest: ContentPackManifest) throws {
        let templatesData = try JSONEncoder().encode(manifest.templates)
        let computed = SHA256.hash(data: templatesData).map { String(format: "%02x", $0) }.joined()
        guard computed == manifest.checksum else {
            throw ContentPackImportError.checksumMismatch
        }
    }

    private func validateAppVersion(manifest: ContentPackManifest) throws {
        let currentVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0"
        if currentVersion.compare(manifest.minAppVersion, options: .numeric) == .orderedAscending {
            throw ContentPackImportError.unsupportedAppVersion(required: manifest.minAppVersion)
        }
    }
}
