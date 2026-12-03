import SwiftUI
import SwiftData

/// Avance contra el tope anual de RESICO. (Versión inicial; faltan gráfica y exportar.)
struct AnioView: View {
    @Query private var cobros: [Cobro]
    private let anio = Calendar.current.component(.year, from: .now)

    private var ingresosDelAnio: Decimal {
        cobros
            .filter { Calendar.current.component(.year, from: $0.fecha) == anio }
            .reduce(Decimal(0)) { $0 + $1.monto }
    }

    var body: some View {
        NavigationStack {
            List {
                if let tabla = CatalogoTablas.tabla(paraAnio: anio) {
                    let avance = CalculadoraRESICO.avanceTope(ingresosDelAnio: ingresosDelAnio, tabla: tabla)
                    Section("Tope anual de RESICO") {
                        ProgressView(value: min(avance, 1))
                            .tint(avance >= 0.9 ? .red : .accentColor)
                        LabeledContent("Llevas", value: Formato.pesos(ingresosDelAnio))
                        LabeledContent("Tope \(String(anio))", value: Formato.pesos(tabla.topeAnual))
                        if avance >= 0.9 {
                            Text("Estás cerca del tope. Si lo rebasas, sales de RESICO.")
                                .foregroundStyle(.red)
                        }
                    }
                }
            }
            .navigationTitle("Año \(String(anio))")
        }
    }
}
