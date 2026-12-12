import Foundation
import StoreKit
import Observation

/// Lleva el estado de la suscripción Deklo Pro usando StoreKit 2.
/// Apple cobra, renueva y valida; aquí solo preguntamos si el usuario tiene derecho a Pro.
@MainActor
@Observable
final class Tienda {
    /// Deben coincidir EXACTAMENTE con los product ID de App Store Connect.
    static let idsProductos: [String] = [
        "com.adrianc0d3.deklo.pro.anual",
        "com.adrianc0d3.deklo.pro.mensual",
    ]

    /// PENDIENTE: publicar la política de privacidad y poner aquí su dirección.
    static let urlPrivacidad = URL(string: "https://github.com/AdrianC0d3/deklo")!
    /// Términos de uso estándar de Apple (EULA), válidos para la App Store.
    static let urlTerminos = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!

    private(set) var esPro = Tienda.modoCapturas

    #if DEBUG
    /// Solo para revisar pantallas en el simulador: abre la app con el argumento `-capturas`
    /// para ver las funciones Pro con datos de ejemplo. No existe en la versión publicada.
    static let modoCapturas = ProcessInfo.processInfo.arguments.contains("-capturas")
    #else
    static let modoCapturas = false
    #endif
    private var escuchaTransacciones: Task<Void, Never>?

    init() {
        escuchaTransacciones = Task { [weak self] in
            // Compras hechas en otro dispositivo, renovaciones, reembolsos, etc.
            for await resultado in Transaction.updates {
                if case .verified(let transaccion) = resultado {
                    await transaccion.finish()
                }
                await self?.actualizar()
            }
        }
        Task {
            // Cierra compras que quedaron pendientes (por ejemplo, si la app se cerró a medio proceso).
            for await resultado in Transaction.unfinished {
                if case .verified(let transaccion) = resultado {
                    await transaccion.finish()
                }
            }
            await actualizar()
        }
    }

    /// Se llama al terminar una compra desde la pantalla de suscripción:
    /// le confirma a Apple que la compra se entregó y actualiza el estado.
    func procesar(_ resultado: Result<Product.PurchaseResult, Error>) async {
        switch resultado {
        case .success(.success(let verificacion)):
            switch verificacion {
            case .verified(let transaccion):
                // La compra recién hecha ya da derecho a Pro, sin esperar a que
                // StoreKit la refleje en currentEntitlements (a veces tarda).
                if Self.daDerecho(transaccion) { esPro = true }
                await transaccion.finish()
                print("[Tienda] Compra verificada: \(transaccion.productID)")
            case .unverified(_, let error):
                print("[Tienda] Compra NO verificada: \(error)")
            }
        case .success(let otro):
            print("[Tienda] Compra sin completar: \(otro)")
        case .failure(let error):
            print("[Tienda] Error en la compra: \(error)")
        }
        await actualizar()
    }

    /// Revisa las suscripciones vigentes del usuario.
    /// Usa currentEntitlements y, como respaldo, la última transacción de cada producto.
    func actualizar() async {
        var activo = false
        for await resultado in Transaction.currentEntitlements {
            if case .verified(let transaccion) = resultado, Self.daDerecho(transaccion) {
                activo = true
            }
        }
        if !activo {
            for id in Self.idsProductos {
                if case .verified(let transaccion)? = await Transaction.latest(for: id),
                   Self.daDerecho(transaccion) {
                    activo = true
                    break
                }
            }
        }
        print("[Tienda] esPro = \(activo)")
        esPro = activo || Self.modoCapturas
    }

    /// Una transacción da derecho a Pro si es de nuestros productos, no fue
    /// reembolsada y no ha vencido.
    private static func daDerecho(_ transaccion: Transaction) -> Bool {
        guard idsProductos.contains(transaccion.productID),
              transaccion.revocationDate == nil
        else { return false }
        if let vence = transaccion.expirationDate, vence < .now { return false }
        return true
    }
}
