import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct ContentPackImportView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var showingFilePicker = false
    @State private var resultMessage: String?
    @State private var isError = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "square.and.arrow.down")
                    .font(.system(size: 48))
                Text("Import a content pack to add or update worksheets without an app update.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)

                if let resultMessage {
                    Text(resultMessage)
                        .foregroundStyle(isError ? .red : .green)
                }

                Button("Choose file") { showingFilePicker = true }
                    .buttonStyle(.borderedProminent)
            }
            .padding(32)
            .navigationTitle("Import content pack")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .fileImporter(isPresented: $showingFilePicker, allowedContentTypes: [.json]) { result in
                switch result {
                case .success(let url):
                    importFile(at: url)
                case .failure(let error):
                    resultMessage = error.localizedDescription
                    isError = true
                }
            }
        }
    }

    private func importFile(at url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        do {
            let service = ContentPackImportService(context: modelContext)
            try service.importPack(from: url)
            resultMessage = "Content pack imported successfully."
            isError = false
        } catch {
            resultMessage = error.localizedDescription
            isError = true
        }
    }
}
