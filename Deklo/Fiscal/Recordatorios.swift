import Foundation
import UserNotifications

/// Un aviso de pago ya calculado (sin depender del sistema de notificaciones, para poder probarlo).
struct Recordatorio: Equatable {
    let id: String
    let fechaAviso: Date
    let titulo: String
    let cuerpo: String
}

enum Recordatorios {
    /// Días antes del 17 en que llega el aviso.
    static let diasDeAnticipacion = 3
    /// Hora del aviso (10:00 a. m.).
    static let horaDelAviso = 10

    /// Avisos para el mes anterior (si aún no vence) y el mes actual.
    static func plan(cobros: [Cobro], hoy: Date, calendario: Calendar = .current) -> [Recordatorio] {
        let inicioMes = calendario.date(from: calendario.dateComponents([.year, .month], from: hoy))!
        let mesAnterior = calendario.date(byAdding: .month, value: -1, to: inicioMes)!

        return [mesAnterior, inicioMes].compactMap { mes in
            let anio = calendario.component(.year, from: mes)
            guard let tabla = CatalogoTablas.tabla(paraAnio: anio) else { return nil }
            let resumen = CalculadoraRESICO.resumenMensual(de: cobros, mes: mes, tabla: tabla, calendario: calendario)
            guard resumen.isrAPagar > 0 else { return nil }

            let limite = CalculadoraRESICO.fechaLimite(paraMes: mes, calendario: calendario)
            var aviso = calendario.date(byAdding: .day, value: -diasDeAnticipacion, to: limite)!
            aviso = calendario.date(bySettingHour: horaDelAviso, minute: 0, second: 0, of: aviso)!
            guard aviso > hoy else { return nil }

            let nombreMes = mes.formatted(.dateTime.month(.wide).locale(Locale(identifier: "es_MX")))
            let partes = calendario.dateComponents([.year, .month], from: mes)
            return Recordatorio(
                id: String(format: "pago-%04d-%02d", partes.year!, partes.month!),
                fechaAviso: aviso,
                titulo: "Paga tu ISR de \(nombreMes)",
                cuerpo: "Te toca pagar \(Formato.pesos(resumen.isrAPagar)) antes del \(Formato.dia(limite))."
            )
        }
    }

    /// Pide permiso para mandar notificaciones. Devuelve si el usuario aceptó.
    static func pedirPermiso() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    /// Borra los avisos anteriores y programa los nuevos.
    static func programar(cobros: [Cobro], activos: Bool, hoy: Date = .now) {
        let centro = UNUserNotificationCenter.current()
        centro.removeAllPendingNotificationRequests()
        guard activos else { return }

        for recordatorio in plan(cobros: cobros, hoy: hoy) {
            let contenido = UNMutableNotificationContent()
            contenido.title = recordatorio.titulo
            contenido.body = recordatorio.cuerpo
            contenido.sound = .default
            let cuando = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: recordatorio.fechaAviso)
            let disparador = UNCalendarNotificationTrigger(dateMatching: cuando, repeats: false)
            centro.add(UNNotificationRequest(identifier: recordatorio.id, content: contenido, trigger: disparador))
        }
    }
}
