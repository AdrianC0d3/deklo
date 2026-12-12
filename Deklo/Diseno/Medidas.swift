import SwiftUI

/// Espacios de Deklo, en una escala de 4 puntos.
enum Espacio {
    static let xs: CGFloat = 4
    static let s: CGFloat = 8
    static let m: CGFloat = 12
    static let l: CGFloat = 16
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
}

/// Radios de esquina.
enum Radio {
    /// Etiquetas y campos chicos.
    static let chico: CGFloat = 12
    /// Tarjetas y grupos de filas.
    static let medio: CGFloat = 20
    /// La tarjeta del ISR.
    static let grande: CGFloat = 24
}

// Los colores viven en Assets.xcassets/Deklo, con su versión clara y oscura.
// Xcode genera un nombre para cada uno: .fondo, .superficie, .texto, .textoSecundario,
// .linea, .principalSuave, .sobrePrincipal, .tarjeta, .tarjetaTexto,
// .tarjetaTextoSecundario, .durazno, .duraznoTexto, .aviso, .avisoSuave y .peligro.
// El color principal (petróleo) es el AccentColor de la app.

extension Color {
    /// Petróleo: botones, enlaces, pestaña activa y gráficas.
    static var principal: Color { .accentColor }
}

extension ShapeStyle where Self == Color {
    static var principal: Color { .accentColor }
}
