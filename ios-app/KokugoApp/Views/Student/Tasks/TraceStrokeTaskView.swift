import SwiftUI
import PencilKit
import SwiftData

struct TraceStrokeTaskView: View {
    let task: WorksheetTask
    let attemptID: UUID
    var onAnswered: (TaskResponse) -> Void

    @Environment(\.modelContext) private var modelContext
    @State private var drawing = PKDrawing()
    @State private var canvasFrame: CGRect = .zero

    private let gradingService = StrokeGradingService()

    var body: some View {
        VStack(spacing: 24) {
            Text(task.prompt)
                .font(.title2.bold())

            ZStack {
                if let character = task.character {
                    Text(character)
                        .font(.system(size: 220, weight: .thin))
                        .foregroundStyle(.gray.opacity(0.25))
                }
                PencilKitCanvas(drawing: $drawing, canvasSize: CGSize(width: 300, height: 300))
                    .background(
                        GeometryReader { proxy in
                            Color.clear.onAppear { canvasFrame = proxy.frame(in: .local) }
                        }
                    )
            }
            .frame(width: 300, height: 300)
            .background(Color.white)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.gray.opacity(0.3)))

            HStack {
                Button("Clear") { drawing = PKDrawing() }
                Spacer()
                Button("Done") { submit() }
                    .buttonStyle(.borderedProminent)
                    .disabled(drawing.strokes.isEmpty)
            }
            .frame(maxWidth: 300)
        }
    }

    private func submit() {
        guard let character = task.character else {
            onAnswered(TaskResponse(taskID: task.id))
            return
        }
        let worksheetRepository = SwiftDataWorksheetRepository(
            context: modelContext,
            attemptRepository: SwiftDataAttemptRepository(context: modelContext)
        )
        let reference = try? worksheetRepository.fetchKanjiReference(character)

        var response = TaskResponse(taskID: task.id)

        if let reference {
            let result = gradingService.grade(drawing: drawing, reference: reference, canvasBounds: canvasFrame)
            let inkFileName = "\(attemptID.uuidString)-\(task.id).drawing"
            try? drawing.dataRepresentation().write(to: PersistenceController.inkDirectory.appendingPathComponent(inkFileName))

            let capture = StrokeCapture(
                attemptID: attemptID,
                taskID: task.id,
                character: character,
                inkFileName: inkFileName,
                strokeCount: result.strokeCount,
                referenceStrokeCount: result.referenceStrokeCount,
                strokeCountMatch: result.strokeCountMatch,
                orderMatch: result.orderMatch,
                averageDirectionDeviationDegrees: result.averageDirectionDeviationDegrees,
                confidence: result.confidence
            )
            modelContext.insert(capture)
            try? modelContext.save()

            response.strokeCaptureID = capture.id
            // nil signals "needs a human look" -- WorksheetView routes any
            // nil-scored response straight to the teacher marking queue.
            response.isCorrect = result.needsTeacherReview ? nil : (result.strokeCountMatch && result.orderMatch)
        }

        onAnswered(response)
    }
}
