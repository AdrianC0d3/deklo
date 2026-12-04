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

    private(set) var esPro = false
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
        if case .success(.success(let verificacion)) = resultado,
           case .verified(let transaccion) = verificacion {
            await transaccion.finish()
        }
        await actualizar()
    }

    /// Revisa las suscripciones vigentes del usuario.
    func actualizar() async {
        var activo = false
        for await resultado in Transaction.currentEntitlements {
            guard case .verified(let transaccion) = resultado,
                  Self.idsProductos.contains(transaccion.productID),
                  transaccion.revocationDate == nil
            else { continue }
            if let vence = transaccion.expirationDate, vence < .now { continue }
            activo = true
        }
        esPro = activo
    }
}
