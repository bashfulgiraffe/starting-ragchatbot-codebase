import SwiftUI
import SwiftData

struct WorksheetView: View {
    let template: WorksheetTemplate
    let attempt: WorksheetAttempt
    var onFinished: () -> Void

    @Environment(\.modelContext) private var modelContext

    @State private var currentIndex = 0
    @State private var responses: [String: TaskResponse] = [:]

    private var currentTask: WorksheetTask? {
        guard currentIndex < template.tasks.count else { return nil }
        return template.tasks[currentIndex]
    }

    var body: some View {
        VStack(spacing: 0) {
            ProgressView(value: Double(currentIndex), total: Double(max(template.tasks.count, 1)))
                .padding()

            if let task = currentTask {
                TaskContainerView(
                    task: task,
                    attemptID: attempt.id,
                    onAnswered: { response in
                        responses[task.id] = response
                        currentIndex += 1
                    }
                )
                .id(task.id)
            } else {
                completionView
            }
        }
    }

    private var completionView: some View {
        VStack(spacing: 24) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 72))
                .foregroundStyle(.green)
            Text("Great work!")
                .font(.largeTitle.bold())
            Button("Done") {
                submit()
                onFinished()
            }
            .font(.title2)
            .buttonStyle(.borderedProminent)
        }
    }

    private func submit() {
        let ordered = template.tasks.compactMap { responses[$0.id] }
        let scored = ordered.filter { $0.isCorrect != nil }
        let autoScore = scored.isEmpty ? 0 : Double(scored.filter { $0.isCorrect == true }.count) / Double(scored.count)
        // Any nil-scored response (free text, or a borderline stroke capture)
        // routes this attempt straight into the teacher's marking queue.
        let needsTeacher = ordered.contains { $0.isCorrect == nil }
        let attemptRepository = SwiftDataAttemptRepository(context: modelContext)
        try? attemptRepository.submit(attempt, responses: ordered, autoScore: autoScore, needsTeacher: needsTeacher)

        // Checks whether this was the last worksheet in the student's level
        // and, if so, flags them ready for the teacher's approval queue.
        try? LevelProgressionEvaluator(context: modelContext).evaluateAfterSubmission(studentID: attempt.studentID)
    }
}
