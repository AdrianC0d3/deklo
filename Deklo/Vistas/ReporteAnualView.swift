import SwiftUI

/// Hoja tamaño carta con el resumen del año, para convertir en PDF.
struct ReporteAnualView: View {
    let anio: Int
    let meses: [MesDelAnio]
    let tope: Decimal

    private var total: Decimal { meses.reduce(0) { $0 + $1.resumen.ingresos } }
    private var totalAPagar: Decimal { meses.reduce(0) { $0 + $1.resumen.isrAPagar } }
    private var totalRetenido: Decimal { meses.reduce(0) { $0 + $1.resumen.isrRetenido } }
    private var totalCausado: Decimal { meses.reduce(0) { $0 + $1.resumen.isrCausado } }
    private var totalAFavor: Decimal { meses.reduce(0) { $0 + $1.resumen.saldoAFavor } }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Deklo · Resumen RESICO \(String(anio))").font(.title2.bold())
                Text("Generado el \(Formato.dia(.now)) de \(String(Calendar.current.component(.year, from: .now)))")
                    .font(.caption).foregroundStyle(.secondary)
            }

            Grid(alignment: .trailing, horizontalSpacing: 10, verticalSpacing: 6) {
                GridRow {
                    Text("Mes").gridColumnAlignment(.leading)
                    Text("Cobrado"); Text("Tasa"); Text("ISR"); Text("Retenido"); Text("A pagar"); Text("A favor")
                }
                .font(.caption.bold())
                Divider()
                ForEach(meses) { mes in
                    GridRow {
                        Text(Formato.nombreMes(mes.inicio)).gridColumnAlignment(.leading)
                        Text(Formato.pesos(mes.resumen.ingresos))
                        Text(Formato.tasa(mes.resumen))
                        Text(Formato.pesos(mes.resumen.isrCausado))
                        Text(Formato.pesos(mes.resumen.isrRetenido))
                        Text(Formato.pesos(mes.resumen.isrAPagar))
                        Text(Formato.pesos(mes.resumen.saldoAFavor))
                    }
                    .font(.caption)
                }
                Divider()
                GridRow {
                    Text("Total").gridColumnAlignment(.leading)
                    Text(Formato.pesos(total)); Text(""); Text(Formato.pesos(totalCausado))
                    Text(Formato.pesos(totalRetenido)); Text(Formato.pesos(totalAPagar))
                    Text(Formato.pesos(totalAFavor))
                }
                .font(.caption.bold())
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)

            Text("Tope anual RESICO: \(Formato.pesos(tope)). Llevas \(Formato.pesos(total)).")
                .font(.caption)
            if totalAFavor > 0 {
                Text("\"A favor\" es lo que te retuvieron de más en los meses en que las retenciones superaron tu ISR. Pregunta a tu contador cómo aprovecharlo.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            Text("Deklo da una estimación. No sustituye la asesoría de un contador.")
                .font(.caption2).foregroundStyle(.secondary)
        }
        .padding(.vertical, 40)
        .padding(.horizontal, 32)
        .frame(width: 612, height: 792, alignment: .topLeading)
        .background(.white)
        .environment(\.colorScheme, .light)
    }
}

extension ReporteAnualView {
    /// Dibuja la vista en un PDF temporal y devuelve su ubicación.
    @MainActor
    func generarPDF() -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Deklo-resumen-\(anio).pdf")
        let renderer = ImageRenderer(content: self)
        var creado = false
        renderer.render { tamano, dibujar in
            var caja = CGRect(origin: .zero, size: tamano)
            guard let pdf = CGContext(url as CFURL, mediaBox: &caja, nil) else { return }
            pdf.beginPDFPage(nil)
            dibujar(pdf)
            pdf.endPDFPage()
            pdf.closePDF()
            creado = true
        }
        return creado ? url : nil
    }
}
