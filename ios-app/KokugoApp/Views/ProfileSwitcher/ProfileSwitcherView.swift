import SwiftUI
import SwiftData

struct ProfileSwitcherView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \StudentProfile.createdAt) private var students: [StudentProfile]
    @Query private var teachers: [TeacherProfile]

    @State private var pendingSelection: PendingSelection?
    @State private var showingCreateTeacher = false
    @State private var showingCreateStudent = false

    private enum PendingSelection: Identifiable {
        case teacher(TeacherProfile)
        case student(StudentProfile)

        var id: String {
            switch self {
            case .teacher(let teacher): return "teacher-\(teacher.id)"
            case .student(let student): return "student-\(student.id)"
            }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 140))], spacing: 24) {
                    ForEach(students) { student in
                        ProfileTile(name: student.name, systemImage: student.avatarSystemImageName) {
                            pendingSelection = .student(student)
                        }
                    }
                    if let teacher = teachers.first {
                        ProfileTile(name: teacher.name, systemImage: "person.badge.key.fill", isTeacher: true) {
                            pendingSelection = .teacher(teacher)
                        }
                    } else {
                        ProfileTile(name: "Set up teacher", systemImage: "plus.circle") {
                            showingCreateTeacher = true
                        }
                    }
                    if teachers.first != nil {
                        ProfileTile(name: "Add student", systemImage: "plus.circle") {
                            showingCreateStudent = true
                        }
                    }
                }
                .padding(32)
            }
            .navigationTitle("Who's practicing?")
        }
        .sheet(item: $pendingSelection) { selection in
            switch selection {
            case .teacher(let teacher):
                PINEntryView(title: "Teacher PIN", expectedLength: 6) { pin in
                    try SwiftDataProfileRepository(context: modelContext).verifyTeacherPIN(pin)
                } onSuccess: {
                    appState.selectTeacher(teacher)
                }
            case .student(let student):
                if student.pinHash != nil {
                    PINEntryView(title: "\(student.name)'s PIN", expectedLength: 4) { pin in
                        try SwiftDataProfileRepository(context: modelContext).verifyStudentPIN(pin, studentID: student.id)
                    } onSuccess: {
                        appState.selectStudent(student)
                    }
                } else {
                    Color.clear.onAppear { appState.selectStudent(student) }
                }
            }
        }
        .sheet(isPresented: $showingCreateTeacher) {
            CreateTeacherView()
        }
        .sheet(isPresented: $showingCreateStudent) {
            CreateStudentView()
        }
    }
}

private struct ProfileTile: View {
    var name: String
    var systemImage: String
    var isTeacher: Bool = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: systemImage)
                    .font(.system(size: 48))
                    .frame(width: 96, height: 96)
                    .background(isTeacher ? Color.orange.opacity(0.2) : Color.blue.opacity(0.15))
                    .clipShape(Circle())
                Text(name)
                    .font(.headline)
                    .foregroundStyle(.primary)
            }
        }
        .buttonStyle(.plain)
    }
}
