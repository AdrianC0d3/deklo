import SwiftUI
import SwiftData

@main
struct DekloApp: App {
    @State private var tienda = Tienda()
    @Environment(\.scenePhase) private var fase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(tienda)
        }
        .modelContainer(for: Cobro.self)
        .onChange(of: fase) { _, nueva in
            // Al volver a la app (por ejemplo, tras cancelar en Ajustes) revisa la suscripción.
            if nueva == .active {
                Task { await tienda.actualizar() }
            }
        }
    }
}
