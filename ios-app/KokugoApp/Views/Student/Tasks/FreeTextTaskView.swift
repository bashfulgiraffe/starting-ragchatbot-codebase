import SwiftUI
import PencilKit

struct FreeTextTaskView: View {
    let task: WorksheetTask
    let attemptID: UUID
    var onAnswered: (TaskResponse) -> Void

    @State private var typedText = ""
    @State private var drawing = PKDrawing()
    @State private var usingHandwriting = false

    var body: some View {
        VStack(spacing: 20) {
            Text(task.prompt).font(.title2.bold())

            if let passage = task.passageText {
                ScrollView {
                    Text(passage).padding()
                }
                .frame(maxHeight: 160)
                .background(Color.gray.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            if task.allowsHandwriting == true {
                Picker("Input", selection: $usingHandwriting) {
                    Text("Type").tag(false)
                    Text("Write").tag(true)
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 240)
            }

            if usingHandwriting {
                PencilKitCanvas(drawing: $drawing, canvasSize: CGSize(width: 500, height: 200))
                    .frame(height: 200)
                    .background(Color.white)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.gray.opacity(0.3)))
            } else {
                TextEditor(text: $typedText)
                    .frame(height: 160)
                    .padding(8)
                    .background(Color.white)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.gray.opacity(0.3)))
            }

            Button("Done") { submit() }
                .buttonStyle(.borderedProminent)
                .disabled(usingHandwriting ? drawing.strokes.isEmpty : typedText.isEmpty)
        }
    }

    private func submit() {
        var response = TaskResponse(taskID: task.id)
        if usingHandwriting {
            let inkFileName = "\(attemptID.uuidString)-\(task.id)-freetext.drawing"
            try? drawing.dataRepresentation().write(to: PersistenceController.inkDirectory.appendingPathComponent(inkFileName))
            response.answerText = "[handwritten: \(inkFileName)]"
        } else {
            response.answerText = typedText
        }
        // Free-text is never auto-scored -- always routed to the teacher
        // marking queue (docs/architecture: keeps the teacher's role
        // substantive from level D onward).
        response.isCorrect = nil
        onAnswered(response)
    }
}
