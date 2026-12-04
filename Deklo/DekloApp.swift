import SwiftUI
import SwiftData

@main
struct DekloApp: App {
    @State private var tienda = Tienda()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(tienda)
        }
        .modelContainer(for: Cobro.self)
    }
}
