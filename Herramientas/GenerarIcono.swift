// Dibuja el ícono de Deklo (recibo con «dk.») en sus tres versiones: clara, oscura y tintada.
// Uso: swift Herramientas/GenerarIcono.swift <Inter-ExtraBold.ttf> <carpeta AppIcon.appiconset>
import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

let argumentos = CommandLine.arguments
guard argumentos.count == 3 else {
    print("Uso: swift GenerarIcono.swift <Inter-ExtraBold.ttf> <carpeta de salida>")
    exit(1)
}
let urlFuente = URL(fileURLWithPath: argumentos[1])
let carpeta = URL(fileURLWithPath: argumentos[2])

guard let descriptores = CTFontManagerCreateFontDescriptorsFromURL(urlFuente as CFURL) as? [CTFontDescriptor],
      let descriptor = descriptores.first else {
    print("No se pudo leer la fuente \(urlFuente.path)")
    exit(1)
}

struct Variante {
    let archivo: String
    let fondo: CGColor
    let recibo: CGColor
    let punto: CGColor
}

func color(_ hex: UInt32, _ alfa: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: alfa)
}

let variantes = [
    Variante(archivo: "Icono-claro.png", fondo: color(0x0F4C5C), recibo: color(0xFFFFFF), punto: color(0xF6B48F)),
    Variante(archivo: "Icono-oscuro.png", fondo: color(0x0E1A1F), recibo: color(0x5CC8DE), punto: color(0xF6B48F)),
    Variante(archivo: "Icono-tintado.png", fondo: color(0x000000), recibo: color(0xFFFFFF), punto: color(0x9A9A9A)),
]

let lado = 1024
let u = CGFloat(lado) / 100   // el diseño está en una cuadrícula de 100 × 100

func dibujar(_ v: Variante) -> CGImage {
    let ctx = CGContext(data: nil, width: lado, height: lado, bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpace(name: CGColorSpace.sRGB)!,
                        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    // Coordenadas con el origen arriba a la izquierda, como en el diseño.
    ctx.translateBy(x: 0, y: CGFloat(lado))
    ctx.scaleBy(x: u, y: -u)

    ctx.setFillColor(v.fondo)
    ctx.fill(CGRect(x: 0, y: 0, width: 100, height: 100))

    // Recibo con 6 dientes abajo.
    let recibo = CGMutablePath()
    recibo.move(to: CGPoint(x: 22, y: 16))
    recibo.addLine(to: CGPoint(x: 78, y: 16))
    recibo.addLine(to: CGPoint(x: 78, y: 84))
    let ancho = 56.0 / 6
    for i in 0..<6 {
        recibo.addLine(to: CGPoint(x: 78 - ancho * (Double(i) + 0.5), y: 76))
        recibo.addLine(to: CGPoint(x: 78 - ancho * Double(i + 1), y: 84))
    }
    recibo.closeSubpath()
    ctx.addPath(recibo)
    ctx.setFillColor(v.recibo)
    ctx.setStrokeColor(v.recibo)
    ctx.setLineWidth(3)
    ctx.setLineJoin(.round)
    ctx.drawPath(using: .fillStroke)

    // «dk» calado en el color del fondo, con el punto durazno.
    let tamano: CGFloat = 29
    let fuente = CTFontCreateWithFontDescriptor(descriptor, tamano, nil)
    let atributos: [NSAttributedString.Key: Any] = [
        NSAttributedString.Key(kCTFontAttributeName as String): fuente,
        NSAttributedString.Key(kCTForegroundColorAttributeName as String): v.fondo,
        NSAttributedString.Key(kCTKernAttributeName as String): -1.2,
    ]
    let linea = CTLineCreateWithAttributedString(NSAttributedString(string: "dk", attributes: atributos))
    let anchoTexto = CTLineGetTypographicBounds(linea, nil, nil, nil)
    let radio = tamano * 0.12
    let separacion = tamano * 0.06
    let total = anchoTexto + separacion + radio * 2
    let x0 = 50 - total / 2
    let base: CGFloat = 50

    ctx.saveGState()
    ctx.translateBy(x: x0, y: base)
    ctx.scaleBy(x: 1, y: -1)   // CoreText dibuja con el eje y hacia arriba
    ctx.textPosition = .zero
    CTLineDraw(linea, ctx)
    ctx.restoreGState()

    ctx.setFillColor(v.punto)
    let cx = x0 + anchoTexto + separacion + radio
    ctx.fillEllipse(in: CGRect(x: cx - radio, y: base - radio * 2 + 0.4, width: radio * 2, height: radio * 2))

    // Renglones del recibo.
    ctx.setStrokeColor(v.fondo.copy(alpha: 0.28)!)
    ctx.setLineCap(.round)
    ctx.setLineWidth(3)
    ctx.setLineDash(phase: 0, lengths: [1, 6])
    ctx.move(to: CGPoint(x: 32, y: 61)); ctx.addLine(to: CGPoint(x: 68, y: 61))
    ctx.strokePath()
    ctx.setLineDash(phase: 0, lengths: [])
    ctx.setLineWidth(3.5)
    ctx.move(to: CGPoint(x: 32, y: 68.5)); ctx.addLine(to: CGPoint(x: 50, y: 68.5))
    ctx.move(to: CGPoint(x: 60, y: 68.5)); ctx.addLine(to: CGPoint(x: 68, y: 68.5))
    ctx.strokePath()

    return ctx.makeImage()!
}

for v in variantes {
    let destino = carpeta.appendingPathComponent(v.archivo)
    let salida = CGImageDestinationCreateWithURL(destino as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(salida, dibujar(v), nil)
    CGImageDestinationFinalize(salida)
    print("Listo: \(destino.path)")
}
