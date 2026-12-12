import SwiftUI
import SwiftData

/// Todos los cobros, agrupados por mes. Toca un cobro para editarlo; desliza para borrarlo.
struct HistorialView: View {
    @Query(sort: \Cobro.fecha, order: .reverse) private var cobros: [Cobro]
    @Environment(\.modelContext) private var contexto
    @State private var editando: Cobro?

    private var meses: [(inicio: Date, cobros: [Cobro])] {
        let calendario = Calendar.current
        let grupos = Dictionary(grouping: cobros) {
            calendario.date(from: calendario.dateComponents([.year, .month], from: $0.fecha))!
        }
        return grupos.keys.sorted(by: >).map { ($0, grupos[$0]!) }
    }

    var body: some View {
        NavigationStack {
            List {
                if cobros.isEmpty {
                    Text("Aquí aparecerán tus cobros por mes.")
                        .foregroundStyle(Color.textoSecundario)
                        .filasDeklo()
                }
                ForEach(meses, id: \.inicio) { mes in
                    Section {
                        ForEach(mes.cobros) { cobro in
                            Button { editando = cobro } label: { FilaCobro(cobro: cobro) }
                        }
                        .onDelete { indices in
                            for indice in indices { contexto.delete(mes.cobros[indice]) }
                        }
                    } header: {
                        HStack {
                            EncabezadoSeccion(Formato.mes(mes.inicio))
                            Spacer()
                            Text(Formato.pesos(mes.cobros.reduce(Decimal(0)) { $0 + $1.monto }))
                                .font(.deklo(.etiqueta))
                                .monospacedDigit()
                                .foregroundStyle(Color.textoSecundario)
                        }
                    }
                    .filasDeklo()
                }
            }
            .estiloDeklo()
            .navigationTitle("Historial")
            .sheet(item: $editando) { cobro in
                AgregarCobroView(editando: cobro)
            }
        }
    }
}
