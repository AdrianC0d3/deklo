import Foundation

enum Formato {
    static func pesos(_ valor: Decimal) -> String {
        valor.formatted(.currency(code: "MXN").locale(Locale(identifier: "es_MX")))
    }

    static func porcentaje(_ tasa: Decimal) -> String {
        tasa.formatted(.percent.precision(.fractionLength(2)).locale(Locale(identifier: "es_MX")))
    }

    static func mes(_ fecha: Date) -> String {
        fecha.formatted(.dateTime.month(.wide).year().locale(Locale(identifier: "es_MX"))).capitalized
    }

    static func dia(_ fecha: Date) -> String {
        fecha.formatted(.dateTime.day().month(.wide).locale(Locale(identifier: "es_MX")))
    }
}
