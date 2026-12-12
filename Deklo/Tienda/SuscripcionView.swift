import SwiftUI
import StoreKit

/// Pantalla para suscribirse a Deklo Pro. Usa la vista oficial de Apple,
/// que muestra precios, prueba gratis y "Restaurar compras" como pide la revisión.
struct SuscripcionView: View {
    @Environment(Tienda.self) private var tienda
    @Environment(\.dismiss) private var cerrar

    var body: some View {
        SubscriptionStoreView(productIDs: Tienda.idsProductos) {
            VStack(spacing: 16) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(Color.principal)
                Text("Deklo Pro")
                    .font(Fuentes.fuente(34, .extranegrita, relativaA: .largeTitle))
                    .foregroundStyle(Color.texto)
                VStack(alignment: .leading, spacing: 10) {
                    Beneficio(icono: "function", texto: "Tu ISR de RESICO calculado cada mes")
                    Beneficio(icono: "bell.badge", texto: "Aviso antes del día 17 con la cantidad a pagar")
                    Beneficio(icono: "gauge.with.dots.needle.67percent", texto: "Avance contra el tope anual")
                    Beneficio(icono: "square.and.arrow.up", texto: "Reportes en PDF y CSV para tu contador")
                }
                Text("Prueba 7 días gratis. Cancela cuando quieras desde Ajustes.")
                    .font(.deklo(.nota))
                    .foregroundStyle(Color.textoSecundario)
            }
            .font(.deklo(.cuerpo))
            .padding()
        }
        .storeButton(.visible, for: .restorePurchases)
        .subscriptionStorePolicyDestination(url: Tienda.urlPrivacidad, for: .privacyPolicy)
        .subscriptionStorePolicyDestination(url: Tienda.urlTerminos, for: .termsOfService)
        .onInAppPurchaseCompletion { _, resultado in
            await tienda.procesar(resultado)
            if tienda.esPro { cerrar() }
        }
    }
}

private struct Beneficio: View {
    let icono: String
    let texto: String

    var body: some View {
        Label {
            Text(texto)
        } icon: {
            Image(systemName: icono).foregroundStyle(Color.principal)
        }
    }
}

/// Recuadro que se muestra en lugar de una función Pro.
struct BloqueoPro: View {
    let texto: String
    @State private var mostrandoSuscripcion = false

    var body: some View {
        Button {
            mostrandoSuscripcion = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "lock.fill")
                    .foregroundStyle(Color.principal)
                    .frame(width: 36, height: 36)
                    .background(Color.principalSuave, in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(texto)
                        .foregroundStyle(Color.texto)
                    Text("Desbloquéalo con Deklo Pro · 7 días gratis")
                        .font(.deklo(.nota))
                        .foregroundStyle(Color.textoSecundario)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.deklo(.nota))
                    .foregroundStyle(Color.textoSecundario)
            }
        }
        .sheet(isPresented: $mostrandoSuscripcion) {
            SuscripcionView()
        }
    }
}
