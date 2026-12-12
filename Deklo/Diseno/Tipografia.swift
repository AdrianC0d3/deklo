import SwiftUI
import CoreText
#if canImport(UIKit)
import UIKit
#endif

/// Fuente de Deklo: Inter. Los archivos van en `Recursos/Fuentes`; si no están,
/// la app usa la fuente del sistema con los mismos tamaños.
enum Fuentes {
    /// Pesos de Inter que usa la app, con su nombre PostScript.
    enum Peso: String, CaseIterable {
        case regular = "Inter-Regular"
        case medio = "Inter-Medium"
        case seminegrita = "Inter-SemiBold"
        case negrita = "Inter-Bold"
        case extranegrita = "Inter-ExtraBold"

        var sistema: Font.Weight {
            switch self {
            case .regular: .regular
            case .medio: .medium
            case .seminegrita: .semibold
            case .negrita: .bold
            case .extranegrita: .heavy
            }
        }
    }

    /// Registra los archivos de Inter del paquete. Llamar una vez al abrir la app.
    static func registrar() {
        let urls = ["ttf", "otf"].flatMap { Bundle.main.urls(forResourcesWithExtension: $0, subdirectory: nil) ?? [] }
            .filter { $0.lastPathComponent.hasPrefix("Inter") }
        for url in urls {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
        interDisponible = existe(Peso.regular.rawValue)
    }

    private(set) static var interDisponible = false

    private static func existe(_ nombre: String) -> Bool {
        let fuente = CTFontCreateWithName(nombre as CFString, 12, nil)
        return (CTFontCopyPostScriptName(fuente) as String) == nombre
    }

    /// Inter si está disponible; si no, la del sistema. Siempre crece con el tamaño de letra del usuario.
    static func fuente(_ tamano: CGFloat, _ peso: Peso, relativaA estilo: Font.TextStyle) -> Font {
        if interDisponible {
            return .custom(peso.rawValue, size: tamano, relativeTo: estilo)
        }
        return .system(estilo, weight: peso.sistema)
    }

    #if canImport(UIKit)
    /// Títulos de la barra de navegación en Inter. Llamar desde `didFinishLaunching`:
    /// si se llama antes (en el init de la App), iOS pierde el color de acento.
    static func configurarBarras() {
        guard interDisponible,
              let grande = UIFont(name: Peso.negrita.rawValue, size: 34),
              let chico = UIFont(name: Peso.seminegrita.rawValue, size: 17) else { return }
        let barra = UINavigationBar.appearance()
        barra.largeTitleTextAttributes = [.font: UIFontMetrics(forTextStyle: .largeTitle).scaledFont(for: grande)]
        barra.titleTextAttributes = [.font: UIFontMetrics(forTextStyle: .headline).scaledFont(for: chico)]
    }
    #endif
}

/// Escala de texto de Deklo. Úsala con `.font(.deklo(.cuerpo))`.
enum EstiloTexto {
    /// Cifra protagonista: el ISR a pagar.
    case cifraGrande
    /// Títulos de tarjetas y hojas.
    case titulo
    /// Texto normal de filas y formularios.
    case cuerpo
    /// Texto normal con más peso.
    case cuerpoFuerte
    /// Etiquetas sobre cifras y textos de apoyo.
    case subtitulo
    /// Fechas, notas y pies de sección.
    case nota
    /// Encabezados de sección y etiquetas cortas.
    case etiqueta

    var fuente: Font {
        switch self {
        case .cifraGrande: Fuentes.fuente(48, .negrita, relativaA: .largeTitle)
        case .titulo: Fuentes.fuente(22, .negrita, relativaA: .title2)
        case .cuerpo: Fuentes.fuente(17, .regular, relativaA: .body)
        case .cuerpoFuerte: Fuentes.fuente(17, .seminegrita, relativaA: .body)
        case .subtitulo: Fuentes.fuente(15, .medio, relativaA: .subheadline)
        case .nota: Fuentes.fuente(13, .regular, relativaA: .footnote)
        case .etiqueta: Fuentes.fuente(13, .seminegrita, relativaA: .footnote)
        }
    }
}

extension Font {
    static func deklo(_ estilo: EstiloTexto) -> Font { estilo.fuente }
}
