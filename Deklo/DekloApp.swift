import SwiftUI
import SwiftData

@main
struct DekloApp: App {
    @State private var tienda = Tienda()
    #if canImport(UIKit)
    @UIApplicationDelegateAdaptor private var delegado: DelegadoApp
    #endif
    @Environment(\.scenePhase) private var fase

    init() {
        Fuentes.registrar()
    }

    var body: some Scene {
        WindowGroup {
            if Tienda.modoCapturas {
                ContentView()
                    .environment(tienda)
                    .modelContainer(DatosDePrueba.contenedor)
            } else {
                ContentView()
                    .environment(tienda)
            }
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

#if canImport(UIKit)
/// Ajustes de UIKit que necesitan la app ya lanzada.
final class DelegadoApp: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions opciones: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        Fuentes.configurarBarras()
        return true
    }
}
#endif
