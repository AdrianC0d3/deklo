import Foundation

enum Formato {
    static func pesos(_ valor: Decimal) -> String {
        valor.formatted(.currency(code: "MXN").locale(Locale(identifier: "es_MX")))
    }

    /// Cantidad abreviada para ejes de gráficas: $40k, $1.2M. Funciona desde iOS 17.
    static func pesosCorto(_ valor: Double) -> String {
        let numero = { (v: Double) in v.formatted(.number.precision(.fractionLength(0...1)).locale(Locale(identifier: "es_MX"))) }
        switch abs(valor) {
        case 1_000_000...: return "$" + numero(valor / 1_000_000) + "M"
        case 1_000...: return "$" + numero(valor / 1_000) + "k"
        default: return "$" + numero(valor)
        }
    }

    static func porcentaje(_ tasa: Decimal) -> String {
        tasa.formatted(.percent.precision(.fractionLength(2)).locale(Locale(identifier: "es_MX")))
    }

    static func mes(_ fecha: Date) -> String {
        // "diciembre de 2026" -> "Diciembre de 2026" (solo la primera letra en mayúscula)
        let texto = fecha.formatted(.dateTime.month(.wide).year().locale(Locale(identifier: "es_MX")))
        return texto.prefix(1).uppercased() + texto.dropFirst()
    }

    static func dia(_ fecha: Date) -> String {
        fecha.formatted(.dateTime.day().month(.wide).locale(Locale(identifier: "es_MX")))
    }
}
