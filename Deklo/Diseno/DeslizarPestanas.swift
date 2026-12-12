import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

extension View {
    /// Deslizar de derecha a izquierda va a la pestaña siguiente; de izquierda a derecha, a la anterior.
    ///
    /// Usa el gesto de deslizar de UIKit: si el dedo empieza sobre un cobro, gana el gesto de la fila
    /// (deslizar a la izquierda para borrar) y la pestaña no cambia.
    @ViewBuilder
    func cambiarPestanaAlDeslizar(_ seleccion: Binding<Pestana>) -> some View {
        #if canImport(UIKit)
        if #available(iOS 18.0, *) {
            self
                .contentShape(Rectangle())   // también responde en el espacio vacío bajo la lista
                .gesture(GestoDeslizar(direccion: .left) { mover(seleccion, 1) })
                .gesture(GestoDeslizar(direccion: .right) { mover(seleccion, -1) })
        } else {
            self
        }
        #else
        self
        #endif
    }

    private func mover(_ seleccion: Binding<Pestana>, _ paso: Int) {
        if let nueva = seleccion.wrappedValue.vecina(paso) {
            seleccion.wrappedValue = nueva
        }
    }
}

#if canImport(UIKit)
/// Un deslizamiento rápido en una dirección.
@available(iOS 18.0, *)
private struct GestoDeslizar: UIGestureRecognizerRepresentable {
    let direccion: UISwipeGestureRecognizer.Direction
    let accion: () -> Void

    func makeUIGestureRecognizer(context: Context) -> UISwipeGestureRecognizer {
        let gesto = UISwipeGestureRecognizer()
        gesto.direction = direccion
        return gesto
    }

    func handleUIGestureRecognizerAction(_ gesto: UISwipeGestureRecognizer, context: Context) {
        if gesto.state == .ended { accion() }
    }
}
#endif
