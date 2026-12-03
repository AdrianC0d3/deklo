import SwiftUI
import SwiftData

@main
struct DekloApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Cobro.self)
    }
}
