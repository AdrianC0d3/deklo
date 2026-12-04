import SwiftUI
import SwiftData
import Charts

/// Avance contra el tope anual, cobros por mes y exportación para el contador.
struct AnioView: View {
    @Query private var cobros: [Cobro]
    @Environment(Tienda.self) private var tienda
    private let anio = Calendar.current.component(.year, from: .now)

    @State private var archivoPDF: URL?
    @State private var archivoCSV: URL?
    @State private var archivoCSVMensual: URL?

    private var ingresosDelAnio: Decimal {
        cobros
            .filter { Calendar.current.component(.year, from: $0.fecha) == anio }
            .reduce(Decimal(0)) { $0 + $1.monto }
    }

    private var meses: [MesDelAnio] { ResumenAnual.meses(de: cobros, anio: anio) }

    /// Cambia cuando cambian los cobros, para regenerar los archivos.
    private var huellaCobros: [String] {
        cobros.map { "\($0.fecha.timeIntervalSince1970)-\($0.monto)-\($0.isrRetenido)-\($0.cliente)" }
    }

    var body: some View {
        NavigationStack {
            List {
                if !tienda.esPro {
                    Section("Tope anual de RESICO") {
                        BloqueoPro(texto: "Ver cuánto te falta para el tope anual")
                    }
                } else if let tabla = CatalogoTablas.tabla(paraAnio: anio) {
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

                Section("Cobros por mes") {
                    if ingresosDelAnio == 0 {
                        Text("Cuando registres cobros, aquí verás cuánto cobraste cada mes.")
                            .foregroundStyle(.secondary)
                    } else {
                        GraficaMensual(meses: meses)
                            .frame(height: 220)
                            .padding(.vertical, 8)
                    }
                }

                Section {
                    if !tienda.esPro {
                        BloqueoPro(texto: "Reportes en PDF y CSV para tu contador")
                    } else {
                        if let archivoPDF {
                            ShareLink(item: archivoPDF) {
                                Label("Resumen del año (PDF)", systemImage: "doc.richtext")
                            }
                        }
                        if let archivoCSVMensual {
                            ShareLink(item: archivoCSVMensual) {
                                Label("ISR por mes (CSV)", systemImage: "tablecells")
                            }
                        }
                        if let archivoCSV {
                            ShareLink(item: archivoCSV) {
                                Label("Todos los cobros (CSV)", systemImage: "list.bullet.rectangle")
                            }
                        }
                    }
                } header: {
                    Text("Exportar")
                } footer: {
                    Text("Mándalos por correo o WhatsApp a tu contador. El CSV se abre en Excel o Numbers.")
                }
            }
            .navigationTitle("Año \(String(anio))")
            .onAppear(perform: generarArchivos)
            .onChange(of: huellaCobros) { generarArchivos() }
        }
    }

    private func generarArchivos() {
        let meses = self.meses
        let tope = CatalogoTablas.tabla(paraAnio: anio)?.topeAnual ?? 0
        archivoPDF = ReporteAnualView(anio: anio, meses: meses, tope: tope).generarPDF()
        archivoCSVMensual = try? Exportador.guardar(Exportador.csvMensual(meses), nombre: "Deklo-ISR-por-mes-\(anio).csv")
        archivoCSV = try? Exportador.guardar(Exportador.csvCobros(cobros, anio: anio), nombre: "Deklo-cobros-\(anio).csv")
    }
}

/// Barras de lo cobrado cada mes; el mes actual se resalta.
private struct GraficaMensual: View {
    let meses: [MesDelAnio]

    var body: some View {
        Chart(meses) { mes in
            BarMark(
                x: .value("Mes", mes.inicio, unit: .month),
                y: .value("Cobrado", NSDecimalNumber(decimal: mes.resumen.ingresos).doubleValue)
            )
            .foregroundStyle(Calendar.current.isDate(mes.inicio, equalTo: .now, toGranularity: .month) ? Color.accentColor : Color.accentColor.opacity(0.45))
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .month)) { _ in
                AxisValueLabel(format: .dateTime.month(.narrow), centered: true)
            }
        }
        .chartYAxis {
            AxisMarks { valor in
                AxisGridLine()
                AxisValueLabel {
                    if let cantidad = valor.as(Double.self) {
                        Text(Formato.pesosCorto(cantidad))
                    }
                }
            }
        }
    }
}
