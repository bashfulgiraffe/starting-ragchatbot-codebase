import SwiftUI

struct MultipleChoiceTaskView: View {
    let task: WorksheetTask
    var onAnswered: (TaskResponse) -> Void

    @State private var selected: String?

    var body: some View {
        VStack(spacing: 24) {
            Text(task.prompt).font(.title2.bold())

            VStack(spacing: 12) {
                ForEach(task.choices ?? [], id: \.self) { choice in
                    Button {
                        selected = choice
                    } label: {
                        Text(choice)
                            .font(.title3)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(selected == choice ? Color.accentColor.opacity(0.3) : Color.gray.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
            .frame(maxWidth: 400)

            Button("Next") { submit() }
                .buttonStyle(.borderedProminent)
                .disabled(selected == nil)
        }
    }

    private func submit() {
        guard let selected else { return }
        var response = TaskResponse(taskID: task.id)
        response.selectedChoice = selected
        response.isCorrect = selected == task.correctAnswer
        onAnswered(response)
    }
}
