import SwiftUI
import SwiftData

struct LevelUpApprovalView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppState.self) private var appState
    @Query private var students: [StudentProfile]

    @State private var pendingEvents: [ProgressionEvent] = []
    @State private var holdBackNote = ""
    @State private var showingHoldBack: ProgressionEvent?

    var body: some View {
        List {
            if pendingEvents.isEmpty {
                Text("No students are ready to advance right now.")
                    .foregroundStyle(.secondary)
            }
            ForEach(pendingEvents, id: \.id) { event in
                VStack(alignment: .leading, spacing: 8) {
                    Text(studentName(for: event.studentID)).font(.headline)
                    Text("\(event.fromLevelCode) → \(event.toLevelCode)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    HStack {
                        Button("Approve") { approve(event) }
                            .buttonStyle(.borderedProminent)
                        Button("Hold back") { showingHoldBack = event }
                            .buttonStyle(.bordered)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("Level-up approvals")
        .onAppear(perform: load)
        .sheet(item: $showingHoldBack) { event in
            NavigationStack {
                Form {
                    TextField("Reason for holding back", text: $holdBackNote, axis: .vertical)
                }
                .navigationTitle("Hold back")
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") { holdBack(event) }
                    }
                }
            }
        }
    }

    private func load() {
        let markingRepository = SwiftDataMarkingRepository(context: modelContext)
        pendingEvents = (try? markingRepository.fetchPendingProgressionEvents()) ?? []
    }

    private func studentName(for id: UUID) -> String {
        students.first(where: { $0.id == id })?.name ?? "Unknown student"
    }

    private func approve(_ event: ProgressionEvent) {
        guard case .teacher(let teacher) = appState.mode,
              let student = students.first(where: { $0.id == event.studentID }) else { return }
        let markingRepository = SwiftDataMarkingRepository(context: modelContext)
        try? markingRepository.approve(event, teacherID: teacher.id, student: student)
        load()
    }

    private func holdBack(_ event: ProgressionEvent) {
        let markingRepository = SwiftDataMarkingRepository(context: modelContext)
        try? markingRepository.holdBack(event, note: holdBackNote.isEmpty ? "Held back by teacher" : holdBackNote)
        holdBackNote = ""
        showingHoldBack = nil
        load()
    }
}
