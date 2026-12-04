import Foundation

/// Un mes del año con su cálculo de ISR.
struct MesDelAnio: Identifiable, Equatable {
    let inicio: Date
    let resumen: ResumenMensual
    var id: Date { inicio }
}

enum ResumenAnual {
    /// Meses de enero hasta `hasta` (incluido) del año indicado, con su cálculo.
    static func meses(de cobros: [Cobro], anio: Int, hasta: Date = .now, calendario: Calendar = .current) -> [MesDelAnio] {
        guard let tabla = CatalogoTablas.tabla(paraAnio: anio) else { return [] }
        let anioActual = calendario.component(.year, from: hasta)
        let ultimoMes = anio < anioActual ? 12 : (anio == anioActual ? calendario.component(.month, from: hasta) : 0)
        guard ultimoMes > 0 else { return [] }
        return (1...ultimoMes).map { mes in
            let inicio = calendario.date(from: DateComponents(year: anio, month: mes, day: 1))!
            return MesDelAnio(inicio: inicio, resumen: CalculadoraRESICO.resumenMensual(de: cobros, mes: inicio, tabla: tabla, calendario: calendario))
        }
    }
}

/// Genera los archivos que el usuario puede mandar a su contador.
enum Exportador {

    /// CSV con un renglón por cobro del año.
    static func csvCobros(_ cobros: [Cobro], anio: Int, calendario: Calendar = .current) -> String {
        let formatoFecha = Date.ISO8601FormatStyle(timeZone: calendario.timeZone).year().month().day()
        let filas = cobros
            .filter { calendario.component(.year, from: $0.fecha) == anio }
            .sorted { $0.fecha < $1.fecha }
            .map { cobro in
                [cobro.fecha.formatted(formatoFecha), cobro.cliente, numero(cobro.monto), numero(cobro.isrRetenido), cobro.nota]
                    .map(campo)
                    .joined(separator: ",")
            }
        return (["fecha,cliente,monto,isr_retenido,nota"] + filas).joined(separator: "\n") + "\n"
    }

    /// CSV con un renglón por mes y su cálculo de ISR. La tasa queda vacía en meses sin cobros.
    static func csvMensual(_ meses: [MesDelAnio], calendario: Calendar = .current) -> String {
        let filas = meses.map { mes in
            let partes = calendario.dateComponents([.year, .month], from: mes.inicio)
            let r = mes.resumen
            return [String(format: "%04d-%02d", partes.year!, partes.month!), numero(r.ingresos), r.ingresos > 0 ? numero(r.tasa) : "", numero(r.isrCausado), numero(r.isrRetenido), numero(r.isrAPagar), numero(r.saldoAFavor)]
                .joined(separator: ",")
        }
        return (["mes,ingresos,tasa,isr_causado,isr_retenido,isr_a_pagar,saldo_a_favor"] + filas).joined(separator: "\n") + "\n"
    }

    /// Escribe un texto en un archivo temporal y devuelve su ubicación.
    static func guardar(_ texto: String, nombre: String) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(nombre)
        try texto.write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    /// Número sin separador de miles y con punto decimal, para que Excel lo lea igual en cualquier idioma.
    static func numero(_ valor: Decimal) -> String {
        NSDecimalNumber(decimal: valor).stringValue
    }

    /// Pone comillas a un campo si trae comas, comillas o saltos de línea.
    static func campo(_ texto: String) -> String {
        guard texto.contains(where: { ",\"\n\r".contains($0) }) else { return texto }
        return "\"" + texto.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}
