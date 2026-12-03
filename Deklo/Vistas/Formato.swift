import Foundation

enum Formato {
    static func pesos(_ valor: Decimal) -> String {
        valor.formatted(.currency(code: "MXN").locale(Locale(identifier: "es_MX")))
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
