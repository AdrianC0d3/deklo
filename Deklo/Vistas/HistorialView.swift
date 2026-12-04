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
                        .foregroundStyle(.secondary)
                }
                ForEach(meses, id: \.inicio) { mes in
                    Section(Formato.mes(mes.inicio)) {
                        ForEach(mes.cobros) { cobro in
                            Button { editando = cobro } label: { FilaCobro(cobro: cobro) }
                                .tint(.primary)
                        }
                        .onDelete { indices in
                            for indice in indices { contexto.delete(mes.cobros[indice]) }
                        }
                    }
                }
            }
            .navigationTitle("Historial")
            .sheet(item: $editando) { cobro in
                AgregarCobroView(editando: cobro)
            }
        }
    }
}
