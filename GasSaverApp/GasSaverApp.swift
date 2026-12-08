import SwiftUI
import SwiftData

@main
struct GasSaverApp: App {
    @State private var session = SessionStore()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(session)
        }
        // Teammates: add your @Model types to this list as you create them.
        .modelContainer(for: [Vehicle.self])
    }
}
