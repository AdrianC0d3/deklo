import Foundation

/// Resultado del cálculo de un mes.
struct ResumenMensual: Equatable {
    let ingresos: Decimal
    let tasa: Decimal
    let isrCausado: Decimal
    let isrRetenido: Decimal
    /// Lo que hay que pagar al SAT. Nunca es negativo.
    let isrAPagar: Decimal
    /// Retenciones que superan el ISR del mes (no se pagan, se informan).
    let saldoAFavor: Decimal
}

/// Cálculos de ISR para personas físicas en RESICO.
/// Es una estimación: no sustituye la asesoría de un contador.
enum CalculadoraRESICO {

    static func resumenMensual(ingresos: Decimal, isrRetenido: Decimal, tabla: TablaRESICO) -> ResumenMensual {
        let tasa = tabla.tasa(paraIngresosMensuales: ingresos)
        let causado = redondear(ingresos * tasa)
        let diferencia = causado - isrRetenido
        return ResumenMensual(
            ingresos: ingresos,
            tasa: tasa,
            isrCausado: causado,
            isrRetenido: isrRetenido,
            isrAPagar: max(diferencia, 0),
            saldoAFavor: max(-diferencia, 0)
        )
    }

    /// Resumen de los cobros de un mes concreto.
    static func resumenMensual(de cobros: [Cobro], mes: Date, tabla: TablaRESICO, calendario: Calendar = .current) -> ResumenMensual {
        let delMes = cobros.filter { calendario.isDate($0.fecha, equalTo: mes, toGranularity: .month) }
        let ingresos = delMes.reduce(Decimal(0)) { $0 + $1.monto }
        let retenido = delMes.reduce(Decimal(0)) { $0 + $1.isrRetenido }
        return resumenMensual(ingresos: ingresos, isrRetenido: retenido, tabla: tabla)
    }

    /// Qué fracción del tope anual llevas (0 a 1 o más).
    static func avanceTope(ingresosDelAnio: Decimal, tabla: TablaRESICO) -> Double {
        guard tabla.topeAnual > 0 else { return 0 }
        return NSDecimalNumber(decimal: ingresosDelAnio / tabla.topeAnual).doubleValue
    }

    /// Fecha límite de pago: día 17 del mes siguiente al mes de los ingresos.
    static func fechaLimite(paraMes mes: Date, calendario: Calendar = .current) -> Date {
        let inicio = calendario.date(from: calendario.dateComponents([.year, .month], from: mes))!
        let siguiente = calendario.date(byAdding: .month, value: 1, to: inicio)!
        return calendario.date(byAdding: .day, value: 16, to: siguiente)!
    }

    /// Redondea a centavos.
    static func redondear(_ valor: Decimal) -> Decimal {
        var entrada = valor
        var salida = Decimal()
        NSDecimalRound(&salida, &entrada, 2, .plain)
        return salida
    }
}
