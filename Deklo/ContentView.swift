import SwiftUI

/// Las tres pestañas principales de la app, en orden.
enum Pestana: Int, CaseIterable {
    case esteMes, historial, anio

    /// La pestaña de al lado, o nil si ya es la primera o la última.
    func vecina(_ paso: Int) -> Pestana? { Pestana(rawValue: rawValue + paso) }
}

/// Las tres pestañas. Deslizar el dedo a la izquierda o a la derecha pasa a la pestaña de al lado.
struct ContentView: View {
    @State private var seleccion: Pestana = .esteMes

    var body: some View {
        TabView(selection: $seleccion) {
            EsteMesView()
                .cambiarPestanaAlDeslizar($seleccion)
                .tabItem { Label("Este mes", systemImage: "calendar") }
                .tag(Pestana.esteMes)
            HistorialView()
                .cambiarPestanaAlDeslizar($seleccion)
                .tabItem { Label("Historial", systemImage: "list.bullet") }
                .tag(Pestana.historial)
            AnioView()
                .cambiarPestanaAlDeslizar($seleccion)
                .tabItem { Label("Año", systemImage: "chart.bar") }
                .tag(Pestana.anio)
        }
        .font(.deklo(.cuerpo))
        .tint(.principal)
        .sensoryFeedback(.selection, trigger: seleccion)
    }
}

#Preview {
    ContentView()
        .modelContainer(DatosDePrueba.contenedor)
        .environment(Tienda())
}
