import SwiftUI
import PencilKit

/// Reference character overlaid with the student's ink, plus a scrubber to
/// step through it stroke-by-stroke — the replay view referenced in
/// docs/architecture's marking-queue design, for borderline auto-grades a
/// teacher needs to actually look at.
struct StrokeReplayView: View {
    let capture: StrokeCapture
    let task: WorksheetTask

    @State private var drawing: PKDrawing?
    @State private var visibleStrokeCount: Double = 0

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                if let character = task.character {
                    Text(character)
                        .font(.system(size: 160, weight: .thin))
                        .foregroundStyle(.gray.opacity(0.2))
                }
                if let drawing {
                    Image(uiImage: renderedImage(for: drawing, upTo: Int(visibleStrokeCount)))
                        .resizable()
                        .scaledToFit()
                }
            }
            .frame(width: 200, height: 200)
            .background(Color.white)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.gray.opacity(0.3)))

            if let drawing, drawing.strokes.count > 1 {
                Slider(value: $visibleStrokeCount, in: 0...Double(drawing.strokes.count), step: 1)
                Text("Showing \(Int(visibleStrokeCount)) of \(drawing.strokes.count) strokes")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 16) {
                metric("Strokes", "\(capture.strokeCount)/\(capture.referenceStrokeCount)", ok: capture.strokeCountMatch)
                metric("Order", capture.orderMatch ? "OK" : "Off", ok: capture.orderMatch)
                metric("Confidence", String(format: "%.0f%%", capture.confidence * 100), ok: capture.confidence >= 0.85)
            }
        }
        .onAppear(perform: loadDrawing)
    }

    private func metric(_ label: String, _ value: String, ok: Bool) -> some View {
        VStack {
            Text(value).font(.headline).foregroundStyle(ok ? .green : .orange)
            Text(label).font(.caption2).foregroundStyle(.secondary)
        }
    }

    private func loadDrawing() {
        let url = PersistenceController.inkDirectory.appendingPathComponent(capture.inkFileName)
        guard let data = try? Data(contentsOf: url), let loaded = try? PKDrawing(data: data) else { return }
        drawing = loaded
        visibleStrokeCount = Double(loaded.strokes.count)
    }

    private func renderedImage(for drawing: PKDrawing, upTo count: Int) -> UIImage {
        let strokes = Array(drawing.strokes.prefix(max(count, 0)))
        let partial = PKDrawing(strokes: strokes)
        return partial.image(from: CGRect(x: 0, y: 0, width: 200, height: 200), scale: UIScreen.main.scale)
    }
}
