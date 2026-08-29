import SwiftUI
import SwiftData

struct TeacherHomeView: View {
    let teacher: TeacherProfile

    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \StudentProfile.createdAt) private var students: [StudentProfile]

    @State private var showingImport = false
    @State private var showingAddStudent = false

    var body: some View {
        NavigationStack {
            List {
                Section("Roster") {
                    ForEach(students) { student in
                        NavigationLink(value: student) {
                            StudentRosterRow(student: student)
                        }
                    }
                    Button {
                        showingAddStudent = true
                    } label: {
                        Label("Add student", systemImage: "plus.circle")
                    }
                }

                Section {
                    NavigationLink("Marking queue") {
                        MarkingQueueView()
                    }
                    NavigationLink("Level-up approvals") {
                        LevelUpApprovalView()
                    }
                    Button {
                        showingImport = true
                    } label: {
                        Label("Import content pack", systemImage: "square.and.arrow.down")
                    }
                }
            }
            .navigationTitle("Teacher — \(teacher.name)")
            .navigationDestination(for: StudentProfile.self) { student in
                StudentDetailView(student: student)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Switch profile") { appState.signOut() }
                }
            }
            .sheet(isPresented: $showingImport) {
                ContentPackImportView()
            }
            .sheet(isPresented: $showingAddStudent) {
                CreateStudentView()
            }
        }
    }
}

private struct StudentRosterRow: View {
    let student: StudentProfile
    @Environment(\.modelContext) private var modelContext
    @State private var pendingCount = 0

    var body: some View {
        HStack {
            Image(systemName: student.avatarSystemImageName)
            VStack(alignment: .leading) {
                Text(student.name).font(.headline)
                Text("Level \(student.currentLevelCode)").font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            if pendingCount > 0 {
                Text("\(pendingCount)")
                    .font(.caption.bold())
                    .padding(6)
                    .background(Color.orange)
                    .foregroundStyle(.white)
                    .clipShape(Circle())
            }
        }
        .onAppear {
            let attemptRepository = SwiftDataAttemptRepository(context: modelContext)
            let needing = (try? attemptRepository.fetchAttemptsNeedingReview()) ?? []
            pendingCount = needing.filter { $0.studentID == student.id }.count
        }
    }
}
