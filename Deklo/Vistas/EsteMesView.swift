import SwiftUI
import SwiftData

/// Pestaña principal: cuánto ISR toca pagar este mes y para cuándo.
struct EsteMesView: View {
    @Query(sort: \Cobro.fecha, order: .reverse) private var cobros: [Cobro]
    @Environment(\.modelContext) private var contexto
    @Environment(Tienda.self) private var tienda
    @State private var mostrandoAgregar = false
    @State private var editando: Cobro?
    @AppStorage("recordatoriosActivos") private var recordatoriosActivos = false

    /// Cambia cuando se agrega, borra o edita un cobro, para reprogramar los avisos.
    private var huellaCobros: [String] {
        cobros.map { "\($0.fecha.timeIntervalSince1970)-\($0.monto)-\($0.isrRetenido)" }
    }

    private let hoy = Date.now
    private var tabla: TablaRESICO? {
        CatalogoTablas.tabla(paraAnio: Calendar.current.component(.year, from: hoy))
    }
    private var cobrosDelMes: [Cobro] {
        cobros.filter { Calendar.current.isDate($0.fecha, equalTo: hoy, toGranularity: .month) }
    }

    var body: some View {
        NavigationStack {
            List {
                if let tabla {
                    let resumen = CalculadoraRESICO.resumenMensual(de: cobros, mes: hoy, tabla: tabla)
                    if tienda.esPro {
                        Section {
                            TarjetaISR(resumen: resumen, fechaLimite: CalculadoraRESICO.fechaLimite(paraMes: hoy))
                        }
                        .listRowBackground(Color.tarjeta)

                        Section {
                            FilaDato(titulo: "Cobrado este mes", valor: Formato.pesos(resumen.ingresos))
                            FilaDato(titulo: "Tasa RESICO", valor: Formato.tasa(resumen))
                            FilaDato(titulo: "ISR del mes", valor: Formato.pesos(resumen.isrCausado))
                            FilaDato(titulo: "Te retuvieron", valor: "− " + Formato.pesos(resumen.isrRetenido),
                                     colorValor: resumen.isrRetenido > 0 ? .principal : .textoSecundario)
                        } header: {
                            EncabezadoSeccion("Detalle")
                        }
                        .filasDeklo()
                    } else {
                        Section {
                            FilaDato(titulo: "Cobrado este mes", valor: Formato.pesos(resumen.ingresos))
                            BloqueoPro(texto: "Ver cuánto ISR pagas este mes")
                        }
                        .filasDeklo()
                    }
                } else {
                    Text("No se encontraron las tablas de ISR.")
                        .foregroundStyle(Color.textoSecundario)
                        .filasDeklo()
                }

                Section {
                    if cobrosDelMes.isEmpty {
                        Text("Aún no registras cobros este mes. Toca + para agregar el primero.")
                            .foregroundStyle(Color.textoSecundario)
                    }
                    ForEach(cobrosDelMes) { cobro in
                        Button { editando = cobro } label: { FilaCobro(cobro: cobro) }
                    }
                    .onDelete { indices in
                        for indice in indices { contexto.delete(cobrosDelMes[indice]) }
                    }
                } header: {
                    EncabezadoSeccion("Cobros de \(Formato.nombreMes(hoy).lowercased())")
                }
                .filasDeklo()

                Section {
                    if tienda.esPro {
                        Toggle("Recordarme \(Recordatorios.diasDeAnticipacion) días antes del 17", isOn: $recordatoriosActivos)
                    } else {
                        BloqueoPro(texto: "Aviso antes del día 17")
                    }
                } footer: {
                    PieSeccion("Recibirás una notificación con la cantidad a pagar.")
                }
                .filasDeklo()

                Section {
                } footer: {
                    PieSeccion("Deklo da una estimación. No sustituye la asesoría de un contador.")
                }
            }
            .estiloDeklo()
            .navigationTitle(Formato.mes(hoy))
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        mostrandoAgregar = true
                    } label: {
                        Label("Agregar cobro", systemImage: "plus")
                    }
                    .buttonStyle(.borderedProminent)
                    // iOS pone el ícono en blanco: el petróleo oscuro mantiene el contraste en ambos modos.
                    .tint(Color.tarjeta)
                }
            }
            .sheet(isPresented: $mostrandoAgregar) {
                AgregarCobroView()
            }
            .sheet(item: $editando) { cobro in
                AgregarCobroView(editando: cobro)
            }
            .onChange(of: recordatoriosActivos) { _, activos in
                Task {
                    if activos {
                        let permitido = await Recordatorios.pedirPermiso()
                        if !permitido { recordatoriosActivos = false }
                    }
                    Recordatorios.programar(cobros: cobros, activos: recordatoriosActivos && tienda.esPro)
                }
            }
            .onChange(of: huellaCobros) {
                Recordatorios.programar(cobros: cobros, activos: recordatoriosActivos && tienda.esPro)
            }
            .onChange(of: tienda.esPro) {
                Recordatorios.programar(cobros: cobros, activos: recordatoriosActivos && tienda.esPro)
            }
            .onAppear {
                Recordatorios.programar(cobros: cobros, activos: recordatoriosActivos && tienda.esPro)
            }
        }
    }
}

#Preview {
    EsteMesView()
        .modelContainer(DatosDePrueba.contenedor)
        .environment(Tienda())
}
