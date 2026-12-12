import SwiftUI

// MARK: - Listas y formularios

extension View {
    /// Fondo y letra de Deklo para una List o un Form.
    /// No fija el color del texto, para que botones y enlaces conserven el petróleo.
    func estiloDeklo() -> some View {
        self
            .scrollContentBackground(.hidden)
            .background(Color.fondo)
            .font(.deklo(.cuerpo))
    }

    /// Fondo de las filas de una sección. Aplícalo a cada Section.
    func filasDeklo() -> some View {
        listRowBackground(Color.superficie)
    }
}

/// Encabezado de sección: corto, en gris y con peso.
struct EncabezadoSeccion: View {
    let titulo: String
    init(_ titulo: String) { self.titulo = titulo }

    var body: some View {
        Text(titulo)
            .font(.deklo(.etiqueta))
            .foregroundStyle(Color.textoSecundario)
            .textCase(nil)
    }
}

/// Pie de sección: una nota de ayuda.
struct PieSeccion: View {
    let texto: String
    init(_ texto: String) { self.texto = texto }

    var body: some View {
        Text(texto)
            .font(.deklo(.nota))
            .foregroundStyle(Color.textoSecundario)
    }
}

/// Fila con un dato a la izquierda y su cantidad a la derecha.
struct FilaDato: View {
    let titulo: String
    let valor: String
    var colorValor: Color = .textoSecundario

    var body: some View {
        HStack(spacing: Espacio.m) {
            Text(titulo)
            Spacer(minLength: Espacio.s)
            Text(valor)
                .monospacedDigit()
                .foregroundStyle(colorValor)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Tarjeta del ISR

/// La cifra protagonista: lo que hay que pagar y para cuándo.
/// Va en su propia Section, con `.listRowBackground(Color.tarjeta)`.
struct TarjetaISR: View {
    let resumen: ResumenMensual
    let fechaLimite: Date

    var body: some View {
        VStack(alignment: .leading, spacing: Espacio.s) {
            Text("ISR a pagar")
                .font(.deklo(.subtitulo))
                .foregroundStyle(Color.tarjetaTextoSecundario)
            Text(Formato.pesos(resumen.isrAPagar))
                .font(.deklo(.cifraGrande))
                .monospacedDigit()
                .foregroundStyle(Color.tarjetaTexto)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .contentTransition(.numericText())
            EtiquetaFecha(fecha: fechaLimite)
                .padding(.top, Espacio.xs)
            if resumen.saldoAFavor > 0 {
                Text("Tus retenciones superan el ISR del mes por \(Formato.pesos(resumen.saldoAFavor)).")
                    .font(.deklo(.nota))
                    .foregroundStyle(Color.tarjetaTextoSecundario)
            }
        }
        .padding(.vertical, Espacio.s)
        .accessibilityElement(children: .combine)
    }
}

/// Etiqueta durazno con la fecha límite y los días que faltan.
struct EtiquetaFecha: View {
    let fecha: Date

    private var diasRestantes: Int {
        let calendario = Calendar.current
        return calendario.dateComponents([.day], from: calendario.startOfDay(for: .now), to: calendario.startOfDay(for: fecha)).day ?? 0
    }

    private var cuantoFalta: String {
        switch diasRestantes {
        case ..<0: "ya pasó"
        case 0: "es hoy"
        case 1: "falta 1 día"
        default: "faltan \(diasRestantes) días"
        }
    }

    var body: some View {
        Label {
            Text("Vence el \(Formato.dia(fecha)) · \(cuantoFalta)")
        } icon: {
            Image(systemName: "calendar")
        }
        .font(.deklo(.etiqueta))
        .foregroundStyle(Color.duraznoTexto)
        .padding(.horizontal, Espacio.m)
        .padding(.vertical, 7)
        .background(Color.durazno, in: Capsule())
        .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Cobros

/// Un cobro en una lista: cliente, fecha, monto y retención.
struct FilaCobro: View {
    let cobro: Cobro

    var body: some View {
        HStack(spacing: Espacio.m) {
            AvatarCliente(nombre: cobro.cliente)
            VStack(alignment: .leading, spacing: 2) {
                Text(cobro.cliente.isEmpty ? "Sin cliente" : cobro.cliente)
                    .lineLimit(1)
                Text(Formato.dia(cobro.fecha))
                    .font(.deklo(.nota))
                    .foregroundStyle(Color.textoSecundario)
            }
            Spacer(minLength: Espacio.s)
            VStack(alignment: .trailing, spacing: 2) {
                Text(Formato.pesos(cobro.monto))
                    .font(.deklo(.cuerpoFuerte))
                    .monospacedDigit()
                if cobro.isrRetenido > 0 {
                    Text("Retenido \(Formato.pesos(cobro.isrRetenido))")
                        .font(.deklo(.nota))
                        .monospacedDigit()
                        .foregroundStyle(Color.textoSecundario)
                }
            }
        }
        .foregroundStyle(Color.texto)
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }
}

/// Círculo con las iniciales del cliente.
struct AvatarCliente: View {
    let nombre: String
    @ScaledMetric(relativeTo: .body) private var lado: CGFloat = 36

    private var iniciales: String {
        nombre.split(separator: " ").prefix(2).compactMap(\.first).map { String($0).uppercased() }.joined()
    }

    var body: some View {
        ZStack {
            Circle().fill(Color.principalSuave)
            if iniciales.isEmpty {
                Image(systemName: "person.fill")
                    .font(.system(size: lado * 0.42))
            } else {
                Text(iniciales)
                    .font(Fuentes.fuente(14, .negrita, relativaA: .footnote))
            }
        }
        .foregroundStyle(Color.principal)
        .frame(width: lado, height: lado)
        .accessibilityHidden(true)
    }
}

// MARK: - Avance

/// Barra de avance, por ejemplo contra el tope anual. Cambia a rojo en alerta.
struct BarraAvance: View {
    /// De 0 a 1.
    let valor: Double
    var alerta = false

    var body: some View {
        GeometryReader { espacio in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.linea)
                Capsule()
                    .fill(alerta ? Color.peligro : Color.principal)
                    .frame(width: max(8, espacio.size.width * min(max(valor, 0), 1)))
            }
        }
        .frame(height: 8)
        .accessibilityElement()
        .accessibilityLabel("Avance")
        .accessibilityValue(Text(valor, format: .percent.precision(.fractionLength(0))))
    }
}

// MARK: - Vistas previas

#Preview("Componentes") {
    List {
        Section {
            TarjetaISR(
                resumen: ResumenMensual(ingresos: 48_500, tasa: 0.011, isrCausado: 533.5, isrRetenido: 312.5, isrAPagar: 221, saldoAFavor: 0),
                fechaLimite: Calendar.current.date(byAdding: .day, value: 37, to: .now)!
            )
        }
        .listRowBackground(Color.tarjeta)

        Section {
            FilaDato(titulo: "Cobrado este mes", valor: "$48,500.00")
            FilaDato(titulo: "Te retuvieron", valor: "− $312.50", colorValor: .principal)
            BarraAvance(valor: 0.4).padding(.vertical, Espacio.s)
            BarraAvance(valor: 0.93, alerta: true).padding(.vertical, Espacio.s)
        } header: {
            EncabezadoSeccion("Detalle")
        }
        .filasDeklo()
    }
    .estiloDeklo()
}
