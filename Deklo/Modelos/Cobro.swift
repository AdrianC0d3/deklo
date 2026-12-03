import Foundation
import SwiftData

/// Un pago que recibiste por tu trabajo. Se guarda solo en el teléfono.
@Model
final class Cobro {
    /// Monto cobrado, sin IVA, en pesos.
    var monto: Decimal
    var cliente: String
    var fecha: Date
    /// ISR que te retuvo el cliente (por ejemplo, una empresa). 0 si no hubo retención.
    var isrRetenido: Decimal
    var nota: String

    init(monto: Decimal, cliente: String = "", fecha: Date = .now, isrRetenido: Decimal = 0, nota: String = "") {
        self.monto = monto
        self.cliente = cliente
        self.fecha = fecha
        self.isrRetenido = isrRetenido
        self.nota = nota
    }
}
