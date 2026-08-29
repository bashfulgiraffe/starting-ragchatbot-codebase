import SwiftUI
import SwiftData

struct StudentDetailView: View {
    let student: StudentProfile

    @Environment(\.modelContext) private var modelContext
    @State private var attempts: [WorksheetAttempt] = []

    var body: some View {
        List(attempts, id: \.id) { attempt in
            NavigationLink {
                MarkingDetailView(attempt: attempt)
            } label: {
                HStack {
                    Text(attempt.levelCode)
                    Spacer()
                    Text(attempt.status.rawValue).foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle(student.name)
        .onAppear {
            let attemptRepository = SwiftDataAttemptRepository(context: modelContext)
            attempts = (try? attemptRepository.fetchAttempts(studentID: student.id, levelCode: student.currentLevelCode)) ?? []
        }
    }
}
