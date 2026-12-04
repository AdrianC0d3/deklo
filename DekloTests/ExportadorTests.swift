import Testing
import Foundation
@testable import Deklo

struct ExportadorTests {
    var calendario: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "America/Mexico_City")!
        return c
    }()

    func fecha(_ a: Int, _ m: Int, _ d: Int) -> Date {
        calendario.date(from: DateComponents(year: a, month: m, day: d, hour: 12))!
    }

    @Test func mesesDeEneroAlMesActual() {
        let cobros = [Cobro(monto: 40_000, fecha: fecha(2026, 3, 5))]
        let meses = ResumenAnual.meses(de: cobros, anio: 2026, hasta: fecha(2026, 4, 10), calendario: calendario)
        #expect(meses.count == 4)
        #expect(meses[2].resumen.ingresos == 40_000)
        #expect(meses[2].resumen.isrAPagar == 440)
        #expect(meses[3].resumen.ingresos == 0)
    }

    @Test func anioPasadoTieneDoceMeses() {
        let meses = ResumenAnual.meses(de: [], anio: 2026, hasta: fecha(2027, 2, 1), calendario: calendario)
        #expect(meses.count == 12)
    }

    @Test func csvDeCobros() {
        let cobros = [
            Cobro(monto: 12_500, cliente: "Agencia Norte, SA de CV", fecha: fecha(2026, 3, 5), isrRetenido: Decimal(string: "156.25")!),
            Cobro(monto: 9_000, cliente: "Ana", fecha: fecha(2026, 1, 20)),
            Cobro(monto: 1_000, cliente: "Otro año", fecha: fecha(2025, 12, 31)),
        ]
        let csv = Exportador.csvCobros(cobros, anio: 2026, calendario: calendario)
        #expect(csv == """
        fecha,cliente,monto,isr_retenido,nota
        2026-01-20,Ana,9000,0,
        2026-03-05,"Agencia Norte, SA de CV",12500,156.25,

        """)
    }

    @Test func csvMensual() {
        let cobros = [Cobro(monto: 40_000, fecha: fecha(2026, 1, 5), isrRetenido: 125)]
        let meses = ResumenAnual.meses(de: cobros, anio: 2026, hasta: fecha(2026, 2, 15), calendario: calendario)
        #expect(Exportador.csvMensual(meses, calendario: calendario) == """
        mes,ingresos,tasa,isr_causado,isr_retenido,isr_a_pagar,saldo_a_favor
        2026-01,40000,0.011,440,125,315,0
        2026-02,0,,0,0,0,0

        """)
    }

    @Test func comillasEnCampos() {
        #expect(Exportador.campo("Hola") == "Hola")
        #expect(Exportador.campo("Dijo \"sí\"") == "\"Dijo \"\"sí\"\"\"")
    }
}

struct CampoPesosTests {
    @Test("Limpia lo escrito sin mover nada de lugar", arguments: [
        ("1000", "1000"),
        ("1000.5", "1000.5"),
        ("1000.555", "1000.55"),
        ("1,5", "1.5"),
        ("1.2.3", "1.23"),
        ("$ 1 000", "1000"),
        ("", ""),
    ])
    func limpiar(entrada: String, esperado: String) {
        #expect(Formato.limpiarPesos(entrada) == esperado)
    }

    @Test func leer() {
        #expect(Formato.leerPesos("1000") == 1000)
        #expect(Formato.leerPesos("156.25") == Decimal(string: "156.25"))
        #expect(Formato.leerPesos("") == nil)
        #expect(Formato.leerPesos(".") == nil)
    }
}

struct FormatoTests {
    @Test func guionEnMesSinCobros() {
        let tabla = CatalogoTablas.tabla(paraAnio: 2026)!
        let vacio = CalculadoraRESICO.resumenMensual(ingresos: 0, isrRetenido: 0, tabla: tabla)
        #expect(Formato.tasa(vacio) == "—")
        let conCobros = CalculadoraRESICO.resumenMensual(ingresos: 57_000, isrRetenido: 0, tabla: tabla)
        #expect(Formato.tasa(conCobros) != "—")
    }
}
