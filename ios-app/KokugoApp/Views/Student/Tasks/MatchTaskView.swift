import SwiftUI

struct MatchTaskView: View {
    let task: WorksheetTask
    var onAnswered: (TaskResponse) -> Void

    @State private var selectedLeft: String?
    @State private var matchedRight: Set<String> = []
    @State private var matchedPairs: [MatchPair] = []
    @State private var shuffledRight: [String] = []

    var body: some View {
        VStack(spacing: 24) {
            Text(task.prompt).font(.title2.bold())

            HStack(alignment: .top, spacing: 48) {
                VStack(spacing: 12) {
                    ForEach(task.matchPairs ?? [], id: \.left) { pair in
                        Text(pair.left)
                            .font(.largeTitle)
                            .padding()
                            .frame(width: 100)
                            .background(cellColor(for: pair.left, isLeft: true))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .onTapGesture { selectedLeft = pair.left }
                    }
                }
                VStack(spacing: 12) {
                    ForEach(shuffledRight, id: \.self) { right in
                        Text(right)
                            .font(.largeTitle)
                            .padding()
                            .frame(width: 100)
                            .background(cellColor(for: right, isLeft: false))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .onTapGesture { match(right: right) }
                    }
                }
            }

            if !matchedPairs.isEmpty, matchedPairs.count == (task.matchPairs?.count ?? 0) {
                Button("Next") { submit() }
                    .buttonStyle(.borderedProminent)
            }
        }
        .onAppear {
            shuffledRight = (task.matchPairs ?? []).map(\.right).shuffled()
        }
    }

    private func cellColor(for value: String, isLeft: Bool) -> Color {
        if isLeft, selectedLeft == value { return .accentColor.opacity(0.3) }
        if !isLeft, matchedRight.contains(value) { return .green.opacity(0.3) }
        return Color.gray.opacity(0.1)
    }

    private func match(right: String) {
        guard let left = selectedLeft, !matchedRight.contains(right) else { return }
        matchedPairs.append(MatchPair(left: left, right: right))
        matchedRight.insert(right)
        selectedLeft = nil
    }

    private func submit() {
        var response = TaskResponse(taskID: task.id)
        response.matchSelections = matchedPairs
        let correctPairs = Set((task.matchPairs ?? []).map { "\($0.left)|\($0.right)" })
        let studentPairs = Set(matchedPairs.map { "\($0.left)|\($0.right)" })
        response.isCorrect = correctPairs == studentPairs
        onAnswered(response)
    }
}
