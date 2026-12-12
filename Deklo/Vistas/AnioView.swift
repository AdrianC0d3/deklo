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
                    Section {
                        BloqueoPro(texto: "Ver cuánto te falta para el tope anual")
                    } header: {
                        EncabezadoSeccion("Tope anual de RESICO")
                    }
                    .filasDeklo()
                } else if let tabla = CatalogoTablas.tabla(paraAnio: anio) {
                    let avance = CalculadoraRESICO.avanceTope(ingresosDelAnio: ingresosDelAnio, tabla: tabla)
                    Section {
                        VStack(alignment: .leading, spacing: Espacio.s) {
                            HStack(alignment: .firstTextBaseline, spacing: Espacio.xs) {
                                Text(avance, format: .percent.precision(.fractionLength(0...1)).locale(Locale(identifier: "es_MX")))
                                    .font(.deklo(.titulo))
                                    .monospacedDigit()
                                    .foregroundStyle(avance >= 0.9 ? Color.peligro : Color.texto)
                                Text("del tope")
                                    .font(.deklo(.subtitulo))
                                    .foregroundStyle(Color.textoSecundario)
                            }
                            BarraAvance(valor: avance, alerta: avance >= 0.9)
                        }
                        .padding(.vertical, Espacio.s)
                        FilaDato(titulo: "Llevas", valor: Formato.pesos(ingresosDelAnio))
                        FilaDato(titulo: "Tope \(String(anio))", valor: Formato.pesos(tabla.topeAnual))
                        if avance >= 0.9 {
                            Label("Estás cerca del tope. Si lo rebasas, sales de RESICO.", systemImage: "exclamationmark.triangle.fill")
                                .font(.deklo(.subtitulo))
                                .foregroundStyle(Color.peligro)
                        }
                    } header: {
                        EncabezadoSeccion("Tope anual de RESICO")
                    }
                    .filasDeklo()
                }

                Section {
                    if ingresosDelAnio == 0 {
                        Text("Cuando registres cobros, aquí verás cuánto cobraste cada mes.")
                            .foregroundStyle(Color.textoSecundario)
                    } else {
                        GraficaMensual(meses: meses)
                            .frame(height: 220)
                            .padding(.vertical, Espacio.s)
                    }
                } header: {
                    EncabezadoSeccion("Cobros por mes")
                }
                .filasDeklo()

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
                    EncabezadoSeccion("Exportar")
                } footer: {
                    PieSeccion("Mándalos por correo o WhatsApp a tu contador. El CSV se abre en Excel o Numbers.")
                }
                .filasDeklo()
            }
            .estiloDeklo()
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
            .foregroundStyle(Calendar.current.isDate(mes.inicio, equalTo: .now, toGranularity: .month) ? Color.principal : Color.principal.opacity(0.4))
            .clipShape(RoundedRectangle(cornerRadius: 4))
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .month)) { _ in
                AxisValueLabel(format: .dateTime.month(.narrow), centered: true)
                    .font(.deklo(.nota))
                    .foregroundStyle(Color.textoSecundario)
            }
        }
        .chartYAxis {
            AxisMarks { valor in
                AxisGridLine()
                    .foregroundStyle(Color.linea)
                AxisValueLabel {
                    if let cantidad = valor.as(Double.self) {
                        Text(Formato.pesosCorto(cantidad))
                            .font(.deklo(.nota))
                            .foregroundStyle(Color.textoSecundario)
                    }
                }
            }
        }
    }
}
