import Foundation

/// Tabla de ISR RESICO de un año. Los datos vienen de `TablasRESICO.json`,
/// para poder actualizarlos cada año sin tocar el código.
struct TablaRESICO: Codable, Equatable {
    struct Tramo: Codable, Equatable {
        /// Límite superior de ingresos mensuales del tramo, en pesos.
        let hasta: Decimal
        /// Tasa que se aplica a TODO el ingreso del mes (no es progresiva).
        let tasa: Decimal

        init(hasta: Decimal, tasa: Decimal) {
            self.hasta = hasta
            self.tasa = tasa
        }

        /// JSONDecoder lee los números como Double (0.011 → 0.01100000000000000002),
        /// así que se redondean al leerlos.
        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            hasta = Tramo.redondear(try c.decode(Decimal.self, forKey: .hasta), decimales: 2)
            tasa = Tramo.redondear(try c.decode(Decimal.self, forKey: .tasa), decimales: 4)
        }

        private static func redondear(_ valor: Decimal, decimales: Int) -> Decimal {
            var entrada = valor
            var salida = Decimal()
            NSDecimalRound(&salida, &entrada, decimales, .plain)
            return salida
        }
    }

    let anio: Int
    let topeAnual: Decimal
    let tramosMensuales: [Tramo]

    /// Tasa que corresponde a los ingresos del mes.
    /// Si los ingresos pasan el último tramo, se usa la tasa más alta.
    func tasa(paraIngresosMensuales ingresos: Decimal) -> Decimal {
        for tramo in tramosMensuales where ingresos <= tramo.hasta {
            return tramo.tasa
        }
        return tramosMensuales.last?.tasa ?? 0
    }
}

private struct ArchivoTablas: Codable {
    let anios: [TablaRESICO]
}

enum CatalogoTablas {
    /// Carga todas las tablas del archivo JSON incluido en la app.
    static func cargar(bundle: Bundle = .main) -> [TablaRESICO] {
        guard let url = bundle.url(forResource: "TablasRESICO", withExtension: "json"),
              let datos = try? Data(contentsOf: url),
              let archivo = try? JSONDecoder().decode(ArchivoTablas.self, from: datos)
        else { return [] }
        return archivo.anios.sorted { $0.anio < $1.anio }
    }

    /// Tablas leídas una sola vez al abrir la app.
    static let todas: [TablaRESICO] = cargar()

    /// Tabla del año pedido; si no existe, la más reciente anterior a ese año.
    static func tabla(paraAnio anio: Int, en tablas: [TablaRESICO] = todas) -> TablaRESICO? {
        tablas.last { $0.anio == anio } ?? tablas.last { $0.anio < anio } ?? tablas.first
    }
}
