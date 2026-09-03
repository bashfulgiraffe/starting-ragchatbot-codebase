import Foundation
import PencilKit
import CoreGraphics

struct StrokeGradeResult {
    var strokeCount: Int
    var referenceStrokeCount: Int
    var strokeCountMatch: Bool
    var orderMatch: Bool
    var averageDirectionDeviationDegrees: Double
    var confidence: Double

    /// Matches StrokeCapture.needsTeacherReview's threshold.
    var needsTeacherReview: Bool { confidence < 0.85 }
}

/// Geometric stroke-order/direction/count grading against KanjiVG reference
/// paths (docs/architecture: objective geometry handles order/direction/
/// count; the teacher's eye handles shape quality — this deliberately does
/// not attempt to score how "good" the handwriting looks).
struct StrokeGradingService {
    private struct Segment {
        var start: CGPoint
        var end: CGPoint
    }

    /// KanjiVG's standard canvas is a 109x109 unit square.
    private static let referenceViewBox = CGRect(x: 0, y: 0, width: 109, height: 109)

    func grade(drawing: PKDrawing, reference: KanjiReference, canvasBounds: CGRect) -> StrokeGradeResult {
        let studentStrokes = normalizedStrokes(from: drawing, canvasBounds: canvasBounds)
        let referenceStrokes = reference.strokePathsSVG.map(parseSVGPathEndpoints)

        let strokeCount = studentStrokes.count
        let referenceCount = referenceStrokes.count
        let strokeCountMatch = strokeCount == referenceCount
        let comparableCount = min(strokeCount, referenceCount)

        guard comparableCount > 0 else {
            return StrokeGradeResult(
                strokeCount: strokeCount,
                referenceStrokeCount: referenceCount,
                strokeCountMatch: strokeCountMatch,
                orderMatch: false,
                averageDirectionDeviationDegrees: 180,
                confidence: 0
            )
        }

        var orderMatches = 0
        var totalDeviation: Double = 0

        for index in 0..<comparableCount {
            let student = studentStrokes[index]
            let reference = referenceStrokes[index]

            // Same stroke index counts as "in order" if its start point lands
            // near the reference start point (15% of the bounding box).
            if distance(student.start, reference.start) < 0.15 {
                orderMatches += 1
            }

            totalDeviation += angleDeviationDegrees(
                from: angle(student.start, student.end),
                to: angle(reference.start, reference.end)
            )
        }

        let orderMatch = orderMatches == comparableCount
        let averageDeviation = totalDeviation / Double(comparableCount)

        let countScore = strokeCountMatch
            ? 1.0
            : max(0, 1.0 - Double(abs(strokeCount - referenceCount)) / Double(max(referenceCount, 1)))
        let orderScore = Double(orderMatches) / Double(comparableCount)
        let directionScore = max(0, 1.0 - averageDeviation / 90.0)
        let confidence = (countScore * 0.3) + (orderScore * 0.4) + (directionScore * 0.3)

        return StrokeGradeResult(
            strokeCount: strokeCount,
            referenceStrokeCount: referenceCount,
            strokeCountMatch: strokeCountMatch,
            orderMatch: orderMatch,
            averageDirectionDeviationDegrees: averageDeviation,
            confidence: confidence
        )
    }

    private func normalizedStrokes(from drawing: PKDrawing, canvasBounds: CGRect) -> [Segment] {
        drawing.strokes.map { stroke in
            let points = stroke.path.map(\.location)
            guard let first = points.first, let last = points.last else {
                return Segment(start: .zero, end: .zero)
            }
            return Segment(start: normalize(first, in: canvasBounds), end: normalize(last, in: canvasBounds))
        }
    }

    private func normalize(_ point: CGPoint, in bounds: CGRect) -> CGPoint {
        guard bounds.width > 0, bounds.height > 0 else { return .zero }
        return CGPoint(x: (point.x - bounds.minX) / bounds.width, y: (point.y - bounds.minY) / bounds.height)
    }

    /// KanjiVG path `d` strings start with an "M x,y" move-to; a full SVG
    /// path parser isn't needed for order/direction/count grading, only
    /// each stroke's start and approximate end point.
    private func parseSVGPathEndpoints(_ path: String) -> Segment {
        let tokens = path.split(whereSeparator: { "MLCQ".contains($0) })
        let points = tokens.compactMap(parsePoint)
        guard let first = points.first, let last = points.last else {
            return Segment(start: .zero, end: .zero)
        }
        return Segment(
            start: normalize(first, in: Self.referenceViewBox),
            end: normalize(last, in: Self.referenceViewBox)
        )
    }

    private func parsePoint(_ token: Substring) -> CGPoint? {
        let numbers = token.trimmingCharacters(in: .whitespaces)
            .split(whereSeparator: { $0 == "," || $0 == " " })
            .compactMap { Double($0) }
        guard numbers.count >= 2 else { return nil }
        return CGPoint(x: numbers[0], y: numbers[1])
    }

    private func distance(_ a: CGPoint, _ b: CGPoint) -> Double {
        sqrt(pow(a.x - b.x, 2) + pow(a.y - b.y, 2))
    }

    private func angle(_ from: CGPoint, _ to: CGPoint) -> Double {
        let dy = Double(to.y - from.y)
        let dx = Double(to.x - from.x)
        return atan2(dy, dx) * 180 / Double.pi
    }

    private func angleDeviationDegrees(from a: Double, to b: Double) -> Double {
        let diff = abs(a - b).truncatingRemainder(dividingBy: 360)
        return diff > 180 ? 360 - diff : diff
    }
}
