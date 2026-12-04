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

    /// Deja solo dígitos y un punto decimal con máximo 2 decimales ("1000.555" → "1000.55").
    /// La coma cuenta como punto, porque el teclado numérico la usa en algunos países.
    static func limpiarPesos(_ texto: String) -> String {
        var resultado = ""
        var vioPunto = false
        var decimales = 0
        for caracter in texto {
            if caracter.isASCII, caracter.isNumber {
                if vioPunto {
                    guard decimales < 2 else { continue }
                    decimales += 1
                }
                resultado.append(caracter)
            } else if (caracter == "." || caracter == ","), !vioPunto {
                vioPunto = true
                resultado.append(".")
            }
        }
        return resultado
    }

    /// Convierte lo escrito en un monto. Devuelve nil si está vacío o no es un número.
    static func leerPesos(_ texto: String) -> Decimal? {
        let limpio = limpiarPesos(texto)
        guard !limpio.isEmpty, limpio != "." else { return nil }
        return Decimal(string: limpio, locale: Locale(identifier: "en_US_POSIX"))
    }

    static func porcentaje(_ tasa: Decimal) -> String {
        tasa.formatted(.percent.precision(.fractionLength(2)).locale(Locale(identifier: "es_MX")))
    }

    /// Tasa del mes, o un guion si ese mes no hubo cobros (no aplica ninguna tasa).
    static func tasa(_ resumen: ResumenMensual) -> String {
        resumen.ingresos > 0 ? porcentaje(resumen.tasa) : "—"
    }

    /// Solo el nombre del mes: "Enero".
    static func nombreMes(_ fecha: Date) -> String {
        let texto = fecha.formatted(.dateTime.month(.wide).locale(Locale(identifier: "es_MX")))
        return texto.prefix(1).uppercased() + texto.dropFirst()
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
