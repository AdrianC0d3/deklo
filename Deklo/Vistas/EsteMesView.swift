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
                        Section("Detalle") {
                            LabeledContent("Cobrado este mes", value: Formato.pesos(resumen.ingresos))
                            LabeledContent("Tasa RESICO", value: Formato.tasa(resumen))
                            LabeledContent("ISR del mes", value: Formato.pesos(resumen.isrCausado))
                            LabeledContent("Te retuvieron", value: "− " + Formato.pesos(resumen.isrRetenido))
                        }
                    } else {
                        Section {
                            LabeledContent("Cobrado este mes", value: Formato.pesos(resumen.ingresos))
                            BloqueoPro(texto: "Ver cuánto ISR pagas este mes")
                        }
                    }
                } else {
                    Text("No se encontraron las tablas de ISR.")
                        .foregroundStyle(.secondary)
                }

                Section("Cobros de \(Formato.mes(hoy))") {
                    if cobrosDelMes.isEmpty {
                        Text("Aún no registras cobros este mes. Toca + para agregar el primero.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(cobrosDelMes) { cobro in
                        Button { editando = cobro } label: { FilaCobro(cobro: cobro) }
                            .tint(.primary)
                    }
                    .onDelete { indices in
                        for indice in indices { contexto.delete(cobrosDelMes[indice]) }
                    }
                }

                Section {
                    if tienda.esPro {
                        Toggle("Recordarme \(Recordatorios.diasDeAnticipacion) días antes del 17", isOn: $recordatoriosActivos)
                    } else {
                        BloqueoPro(texto: "Aviso antes del día 17")
                    }
                } footer: {
                    Text("Recibirás una notificación con la cantidad a pagar.")
                }

                Section {
                    Text("Deklo da una estimación. No sustituye la asesoría de un contador.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(Formato.mes(hoy))
            .toolbar {
                Button {
                    mostrandoAgregar = true
                } label: {
                    Label("Agregar cobro", systemImage: "plus")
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

/// El número grande: lo que hay que pagar y cuántos días faltan.
private struct TarjetaISR: View {
    let resumen: ResumenMensual
    let fechaLimite: Date

    private var diasRestantes: Int {
        let calendario = Calendar.current
        return calendario.dateComponents([.day], from: calendario.startOfDay(for: .now), to: calendario.startOfDay(for: fechaLimite)).day ?? 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ISR a pagar")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(Formato.pesos(resumen.isrAPagar))
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .contentTransition(.numericText())
            Text("Fecha límite: \(Formato.dia(fechaLimite)) · faltan \(diasRestantes) días")
                .font(.subheadline)
            if resumen.saldoAFavor > 0 {
                Text("Tus retenciones superan el ISR del mes por \(Formato.pesos(resumen.saldoAFavor)).")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
}

struct FilaCobro: View {
    let cobro: Cobro

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(cobro.cliente.isEmpty ? "Sin cliente" : cobro.cliente)
                Text(Formato.dia(cobro.fecha))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text(Formato.pesos(cobro.monto))
                if cobro.isrRetenido > 0 {
                    Text("Retenido \(Formato.pesos(cobro.isrRetenido))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

#Preview {
    EsteMesView()
        .modelContainer(DatosDePrueba.contenedor)
        .environment(Tienda())
}
