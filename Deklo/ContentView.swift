import SwiftUI

/// Las tres pestañas principales de la app.
struct ContentView: View {
    var body: some View {
        TabView {
            EsteMesView()
                .tabItem { Label("Este mes", systemImage: "calendar") }
            HistorialView()
                .tabItem { Label("Historial", systemImage: "list.bullet") }
            AnioView()
                .tabItem { Label("Año", systemImage: "chart.bar") }
        }
        .font(.deklo(.cuerpo))
        .tint(.principal)
    }
}

#Preview {
    ContentView()
        .modelContainer(DatosDePrueba.contenedor)
        .environment(Tienda())
}
