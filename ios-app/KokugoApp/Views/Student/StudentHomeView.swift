import SwiftUI
import SwiftData

struct StudentHomeView: View {
    let student: StudentProfile

    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext
    @State private var nextTemplate: WorksheetTemplate?
    @State private var activeAttempt: WorksheetAttempt?

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: student.avatarSystemImageName)
                    .font(.system(size: 72))
                Text("Hi, \(student.name)!")
                    .font(.largeTitle.bold())
                Text("Level \(student.currentLevelCode)")
                    .font(.title3)
                    .foregroundStyle(.secondary)

                if let template = nextTemplate {
                    Button {
                        startWorksheet(template)
                    } label: {
                        Text("Start \(template.title)")
                            .font(.title2.bold())
                            .padding()
                            .frame(maxWidth: 320)
                            .background(Color.accentColor)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                } else {
                    Text("No worksheets available for this level yet.")
                        .foregroundStyle(.secondary)
                }

                Spacer()
                Button("Switch profile") { appState.signOut() }
            }
            .padding(40)
            .onAppear(perform: loadNextTemplate)
            .fullScreenCover(item: $activeAttempt) { attempt in
                if let template = nextTemplate {
                    WorksheetView(template: template, attempt: attempt) {
                        activeAttempt = nil
                        loadNextTemplate()
                    }
                }
            }
        }
    }

    private func loadNextTemplate() {
        let worksheetRepository = SwiftDataWorksheetRepository(
            context: modelContext,
            attemptRepository: SwiftDataAttemptRepository(context: modelContext)
        )
        nextTemplate = try? worksheetRepository.nextTemplate(for: student)
    }

    private func startWorksheet(_ template: WorksheetTemplate) {
        let attemptRepository = SwiftDataAttemptRepository(context: modelContext)
        activeAttempt = try? attemptRepository.startAttempt(studentID: student.id, template: template)
    }
}
