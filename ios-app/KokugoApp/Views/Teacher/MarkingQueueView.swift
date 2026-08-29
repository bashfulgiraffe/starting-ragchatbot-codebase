import SwiftUI
import SwiftData

struct MarkingQueueView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var students: [StudentProfile]
    @Query private var templates: [WorksheetTemplate]
    @State private var attempts: [WorksheetAttempt] = []

    var body: some View {
        List(attempts, id: \.id) { attempt in
            NavigationLink {
                MarkingDetailView(attempt: attempt)
            } label: {
                VStack(alignment: .leading) {
                    Text(studentName(for: attempt.studentID))
                        .font(.headline)
                    Text(templateTitle(for: attempt.templateID))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(attempt.status == .needsTeacher ? "Needs review" : "Pending review")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }
        }
        .navigationTitle("Marking queue")
        .onAppear(perform: load)
        .refreshable { load() }
    }

    private func load() {
        let attemptRepository = SwiftDataAttemptRepository(context: modelContext)
        attempts = (try? attemptRepository.fetchAttemptsNeedingReview()) ?? []
    }

    private func studentName(for id: UUID) -> String {
        students.first(where: { $0.id == id })?.name ?? "Unknown student"
    }

    private func templateTitle(for id: UUID) -> String {
        templates.first(where: { $0.id == id })?.title ?? "Worksheet"
    }
}
