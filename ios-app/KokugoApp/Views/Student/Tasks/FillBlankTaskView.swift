import SwiftUI

struct FillBlankTaskView: View {
    let task: WorksheetTask
    var onAnswered: (TaskResponse) -> Void

    @State private var selected: String?

    var body: some View {
        VStack(spacing: 24) {
            Text(task.prompt).font(.title2.bold())

            if let sentence = task.sentenceTemplate {
                Text(sentence.replacingOccurrences(of: "＿", with: selected.map { "「\($0)」" } ?? "＿"))
                    .font(.title)
            }

            HStack(spacing: 16) {
                ForEach(task.wordBank ?? [], id: \.self) { word in
                    Button {
                        selected = word
                    } label: {
                        Text(word)
                            .font(.title2)
                            .padding()
                            .background(selected == word ? Color.accentColor.opacity(0.3) : Color.gray.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }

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
