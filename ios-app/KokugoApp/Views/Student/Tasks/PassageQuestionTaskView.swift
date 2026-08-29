import SwiftUI

struct PassageQuestionTaskView: View {
    let task: WorksheetTask
    var onAnswered: (TaskResponse) -> Void

    @State private var selected: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(task.prompt).font(.title2.bold())

            ScrollView {
                Text(task.passageText ?? "")
                    .font(.title3)
                    .padding()
            }
            .frame(maxHeight: 200)
            .background(Color.gray.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            if let question = task.questionPrompt {
                Text(question).font(.title3.bold())
            }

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

            Button("Next") { submit() }
                .buttonStyle(.borderedProminent)
                .disabled(selected == nil)
                .frame(maxWidth: .infinity, alignment: .center)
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
