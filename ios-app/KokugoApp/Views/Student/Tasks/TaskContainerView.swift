import SwiftUI

/// Maps a task's `type` to its rendering view — the same dispatch table
/// serves every level (docs/architecture: one rendering engine, 7A through
/// the highest level, only the task mix per template changes).
struct TaskContainerView: View {
    let task: WorksheetTask
    let attemptID: UUID
    var onAnswered: (TaskResponse) -> Void

    var body: some View {
        Group {
            switch task.type {
            case .traceStroke:
                TraceStrokeTaskView(task: task, attemptID: attemptID, onAnswered: onAnswered)
            case .match:
                MatchTaskView(task: task, onAnswered: onAnswered)
            case .fillBlank:
                FillBlankTaskView(task: task, onAnswered: onAnswered)
            case .multipleChoice:
                MultipleChoiceTaskView(task: task, onAnswered: onAnswered)
            case .passageQuestion:
                PassageQuestionTaskView(task: task, onAnswered: onAnswered)
            case .freeText:
                FreeTextTaskView(task: task, attemptID: attemptID, onAnswered: onAnswered)
            }
        }
        .padding(32)
    }
}
