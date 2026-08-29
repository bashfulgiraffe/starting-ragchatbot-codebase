import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        switch appState.mode {
        case .selectingProfile:
            ProfileSwitcherView()
        case .student(let student):
            StudentHomeView(student: student)
        case .teacher(let teacher):
            TeacherHomeView(teacher: teacher)
        }
    }
}
