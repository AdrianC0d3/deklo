import Foundation
import SwiftData

/// Datos de ejemplo para las vistas previas de Xcode.
@MainActor
enum DatosDePrueba {
    static let contenedor: ModelContainer = {
        let contenedor = try! ModelContainer(for: Cobro.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let contexto = contenedor.mainContext
        contexto.insert(Cobro(monto: 18_000, cliente: "Estudio Luna"))
        contexto.insert(Cobro(monto: 12_500, cliente: "Agencia Norte SA de CV", isrRetenido: 156.25))
        contexto.insert(Cobro(monto: 9_000, cliente: "Cliente particular", fecha: .now.addingTimeInterval(-40 * 86_400)))
        return contenedor
    }()
}
