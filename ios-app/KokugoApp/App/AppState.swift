import Foundation

enum SessionMode {
    case selectingProfile
    case student(StudentProfile)
    case teacher(TeacherProfile)
}

@Observable
final class AppState {
    var mode: SessionMode = .selectingProfile

    func selectStudent(_ student: StudentProfile) {
        mode = .student(student)
    }

    func selectTeacher(_ teacher: TeacherProfile) {
        mode = .teacher(teacher)
    }

    func signOut() {
        mode = .selectingProfile
    }
}
