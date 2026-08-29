import SwiftUI
import SwiftData

@main
struct KokugoApp: App {
    let modelContainer: ModelContainer = PersistenceController.makeContainer()
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appState)
        }
        .modelContainer(modelContainer)
    }
}
