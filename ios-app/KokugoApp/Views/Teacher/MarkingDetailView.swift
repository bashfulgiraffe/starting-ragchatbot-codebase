import SwiftUI
import SwiftData

struct MarkingDetailView: View {
    let attempt: WorksheetAttempt

    @Environment(\.modelContext) private var modelContext
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @Query private var templates: [WorksheetTemplate]
    @Query private var strokeCaptures: [StrokeCapture]

    @State private var verdicts: [String: Verdict] = [:]
    @State private var note = ""

    private var template: WorksheetTemplate? {
        templates.first(where: { $0.id == attempt.templateID })
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ForEach(template?.tasks ?? [], id: \.id) { task in
                    taskCard(task: task)
                }

                TextField("Note for this attempt (optional)", text: $note, axis: .vertical)
                    .textFieldStyle(.roundedBorder)

                Button("Save marking") { saveMarking() }
                    .buttonStyle(.borderedProminent)
            }
            .padding()
        }
        .navigationTitle("Marking")
    }

    @ViewBuilder
    private func taskCard(task: WorksheetTask) -> some View {
        let response = attempt.taskResponses.first(where: { $0.taskID == task.id })

        VStack(alignment: .leading, spacing: 12) {
            Text(task.prompt).font(.headline)

            switch task.type {
            case .traceStroke:
                if let captureID = response?.strokeCaptureID,
                   let capture = strokeCaptures.first(where: { $0.id == captureID }) {
                    StrokeReplayView(capture: capture, task: task)
                }
            case .freeText:
                Text(response?.answerText ?? "").italic()
            default:
                if let selected = response?.selectedChoice {
                    Text("Answered: \(selected)")
                }
                if let correct = task.correctAnswer {
                    Text("Correct answer: \(correct)").foregroundStyle(.secondary)
                }
                if let auto = response?.isCorrect {
                    Text(auto ? "Auto-graded correct" : "Auto-graded incorrect")
                        .font(.caption)
                        .foregroundStyle(auto ? .green : .red)
                }
            }

            Picker("Verdict", selection: Binding(
                get: { verdicts[task.id] ?? defaultVerdict(for: response) },
                set: { verdicts[task.id] = $0 }
            )) {
                Text("Correct").tag(Verdict.correct)
                Text("Needs work").tag(Verdict.needsWork)
                Text("Overridden").tag(Verdict.overridden)
            }
            .pickerStyle(.segmented)
        }
        .padding()
        .background(Color.gray.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func defaultVerdict(for response: TaskResponse?) -> Verdict {
        response?.isCorrect == true ? .correct : .needsWork
    }

    private func saveMarking() {
        guard case .teacher(let teacher) = appState.mode else { return }
        let markingRepository = SwiftDataMarkingRepository(context: modelContext)
        let taskVerdicts = (template?.tasks ?? []).map { task in
            TaskVerdict(
                taskID: task.id,
                verdict: verdicts[task.id] ?? defaultVerdict(for: attempt.taskResponses.first(where: { $0.taskID == task.id }))
            )
        }
        try? markingRepository.recordMarking(
            attempt: attempt,
            teacherID: teacher.id,
            verdicts: taskVerdicts,
            note: note.isEmpty ? nil : note
        )
        dismiss()
    }
}
