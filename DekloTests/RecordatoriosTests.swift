import Testing
import Foundation
@testable import Deklo

struct RecordatoriosTests {
    var calendario: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "America/Mexico_City")!
        return c
    }()

    func fecha(_ a: Int, _ m: Int, _ d: Int, hora: Int = 12) -> Date {
        calendario.date(from: DateComponents(year: a, month: m, day: d, hour: hora))!
    }

    @Test func avisoTresDiasAntesDel17() {
        let cobros = [Cobro(monto: 40_000, fecha: fecha(2026, 12, 2))]
        let plan = Recordatorios.plan(cobros: cobros, hoy: fecha(2026, 12, 3), calendario: calendario)
        #expect(plan.count == 1)
        let aviso = calendario.dateComponents([.year, .month, .day, .hour], from: plan[0].fechaAviso)
        #expect(aviso.year == 2027 && aviso.month == 1 && aviso.day == 14 && aviso.hour == 10)
        #expect(plan[0].id == "pago-2026-12")
    }

    @Test func incluyeElMesAnteriorSiAunNoVence() {
        let cobros = [
            Cobro(monto: 20_000, fecha: fecha(2026, 11, 20)),
            Cobro(monto: 40_000, fecha: fecha(2026, 12, 2)),
        ]
        let plan = Recordatorios.plan(cobros: cobros, hoy: fecha(2026, 12, 3), calendario: calendario)
        #expect(plan.map(\.id) == ["pago-2026-11", "pago-2026-12"])
    }

    @Test func noAvisaSiElAvisoYaPaso() {
        let cobros = [Cobro(monto: 20_000, fecha: fecha(2026, 11, 20))]
        let plan = Recordatorios.plan(cobros: cobros, hoy: fecha(2026, 12, 15), calendario: calendario)
        #expect(plan.isEmpty)
    }

    @Test func noAvisaSiNoHayNadaQuePagar() {
        let plan = Recordatorios.plan(cobros: [], hoy: fecha(2026, 12, 3), calendario: calendario)
        #expect(plan.isEmpty)
    }
}
