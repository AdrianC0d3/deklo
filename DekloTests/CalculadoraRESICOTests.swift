import Testing
import Foundation
@testable import Deklo

/// Casos para revisar con el contador. Tabla 2026 de RESICO personas físicas.
struct CalculadoraRESICOTests {

    let tabla2026 = TablaRESICO(anio: 2026, topeAnual: 3_500_000, tramosMensuales: [
        .init(hasta: 25_000, tasa: 0.0100),
        .init(hasta: 50_000, tasa: 0.0110),
        .init(hasta: Decimal(string: "83333.33")!, tasa: 0.0150),
        .init(hasta: Decimal(string: "208333.33")!, tasa: 0.0200),
        .init(hasta: Decimal(string: "291666.67")!, tasa: 0.0250),
    ])

    @Test("La tasa se aplica a todo el ingreso del mes", arguments: [
        (Decimal(20_000), Decimal(200)),      // 1.00%
        (Decimal(25_000), Decimal(250)),      // límite exacto del primer tramo
        (Decimal(40_000), Decimal(440)),      // 1.10%
        (Decimal(60_000), Decimal(900)),      // 1.50%
        (Decimal(100_000), Decimal(2_000)),   // 2.00%
        (Decimal(250_000), Decimal(6_250)),   // 2.50%
        (Decimal(400_000), Decimal(10_000)),  // arriba del último tramo: tasa más alta
    ])
    func isrPorTramo(ingresos: Decimal, esperado: Decimal) {
        let resumen = CalculadoraRESICO.resumenMensual(ingresos: ingresos, isrRetenido: 0, tabla: tabla2026)
        #expect(resumen.isrCausado == esperado)
        #expect(resumen.isrAPagar == esperado)
    }

    @Test func retencionesSeRestan() {
        let resumen = CalculadoraRESICO.resumenMensual(ingresos: 40_000, isrRetenido: 300, tabla: tabla2026)
        #expect(resumen.isrAPagar == 140)
        #expect(resumen.saldoAFavor == 0)
    }

    @Test func retencionesMayoresNoDanPagoNegativo() {
        let resumen = CalculadoraRESICO.resumenMensual(ingresos: 20_000, isrRetenido: 250, tabla: tabla2026)
        #expect(resumen.isrAPagar == 0)
        #expect(resumen.saldoAFavor == 50)
    }

    @Test func mesSinIngresos() {
        let resumen = CalculadoraRESICO.resumenMensual(ingresos: 0, isrRetenido: 0, tabla: tabla2026)
        #expect(resumen.isrAPagar == 0)
    }

    @Test func soloCuentanLosCobrosDelMes() {
        var calendario = Calendar(identifier: .gregorian)
        calendario.timeZone = TimeZone(identifier: "America/Mexico_City")!
        let marzo = calendario.date(from: DateComponents(year: 2026, month: 3, day: 10))!
        let abril = calendario.date(from: DateComponents(year: 2026, month: 4, day: 2))!
        let cobros = [
            Cobro(monto: 30_000, fecha: marzo),
            Cobro(monto: 10_000, fecha: marzo, isrRetenido: 125),
            Cobro(monto: 99_000, fecha: abril),
        ]
        let resumen = CalculadoraRESICO.resumenMensual(de: cobros, mes: marzo, tabla: tabla2026, calendario: calendario)
        #expect(resumen.ingresos == 40_000)
        #expect(resumen.isrAPagar == 315)
    }

    @Test func fechaLimiteEsDia17DelMesSiguiente() {
        var calendario = Calendar(identifier: .gregorian)
        calendario.timeZone = TimeZone(identifier: "America/Mexico_City")!
        let diciembre = calendario.date(from: DateComponents(year: 2026, month: 12, day: 28))!
        let limite = CalculadoraRESICO.fechaLimite(paraMes: diciembre, calendario: calendario)
        let partes = calendario.dateComponents([.year, .month, .day], from: limite)
        #expect(partes.year == 2027 && partes.month == 1 && partes.day == 17)
    }

    @Test func avanceDelTopeAnual() {
        let avance = CalculadoraRESICO.avanceTope(ingresosDelAnio: 1_750_000, tabla: tabla2026)
        #expect(abs(avance - 0.5) < 0.0001)
    }

    @Test func elArchivoDeTablasCarga() {
        let tablas = CatalogoTablas.cargar()
        #expect(tablas.map(\.anio).contains(2026))
        #expect(CatalogoTablas.tabla(paraAnio: 2026, en: tablas)?.topeAnual == 3_500_000)
        #expect(CatalogoTablas.tabla(paraAnio: 2027, en: tablas)?.topeAnual == 5_000_000)
    }
}
