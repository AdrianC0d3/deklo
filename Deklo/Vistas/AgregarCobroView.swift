import SwiftUI
import SwiftData

/// Hoja para registrar un cobro en pocos segundos, o para editar uno existente.
struct AgregarCobroView: View {
    @Environment(\.modelContext) private var contexto
    @Environment(\.dismiss) private var cerrar

    /// Si trae un cobro, la hoja lo edita en lugar de crear uno nuevo.
    private let editando: Cobro?

    @State private var montoTexto = ""
    @State private var cliente = ""
    @State private var fecha = Date.now
    @State private var huboRetencion = false
    @State private var retenidoTexto = ""
    @FocusState private var montoEnfocado: Bool

    init(editando: Cobro? = nil) {
        self.editando = editando
        if let cobro = editando {
            _montoTexto = State(initialValue: Exportador.numero(cobro.monto))
            _cliente = State(initialValue: cobro.cliente)
            _fecha = State(initialValue: cobro.fecha)
            _huboRetencion = State(initialValue: cobro.isrRetenido > 0)
            _retenidoTexto = State(initialValue: cobro.isrRetenido > 0 ? Exportador.numero(cobro.isrRetenido) : "")
        }
    }

    /// Tasa sugerida de retención cuando cobras a una empresa.
    /// PENDIENTE: confirmar con el SAT / contador antes de publicar.
    static let tasaRetencionSugerida: Decimal = 0.0125

    private var monto: Decimal? { Formato.leerPesos(montoTexto) }
    private var retenido: Decimal? { Formato.leerPesos(retenidoTexto) }
    private var puedeGuardar: Bool { (monto ?? 0) > 0 }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    CampoPesos(titulo: "Monto sin IVA", texto: $montoTexto, enfocado: $montoEnfocado)
                        .font(.deklo(.titulo))
                        .monospacedDigit()
                    TextField("Cliente (opcional)", text: $cliente)
                    DatePicker("Fecha", selection: $fecha, displayedComponents: .date)
                }
                .filasDeklo()

                Section {
                    Toggle("Me retuvieron ISR", isOn: $huboRetencion)
                        .onChange(of: huboRetencion) { _, activo in
                            if activo, retenidoTexto.isEmpty, let monto {
                                retenidoTexto = Exportador.numero(CalculadoraRESICO.redondear(monto * Self.tasaRetencionSugerida))
                            }
                        }
                    if huboRetencion {
                        CampoPesos(titulo: "ISR retenido", texto: $retenidoTexto)
                    }
                } footer: {
                    if huboRetencion {
                        PieSeccion("Revisa el monto en tu factura o constancia de retención.")
                    }
                }
                .filasDeklo()
            }
            .estiloDeklo()
            .navigationTitle(editando == nil ? "Nuevo cobro" : "Editar cobro")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { cerrar() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar", action: guardar)
                        .disabled(!puedeGuardar)
                }
            }
            .onAppear { if editando == nil { montoEnfocado = true } }
        }
        .presentationDetents([.medium, .large])
    }

    private func guardar() {
        guard let monto, monto > 0 else { return }
        let nombre = cliente.trimmingCharacters(in: .whitespaces)
        let isr = huboRetencion ? (retenido ?? 0) : 0
        if let cobro = editando {
            cobro.monto = monto
            cobro.cliente = nombre
            cobro.fecha = fecha
            cobro.isrRetenido = isr
        } else {
            contexto.insert(Cobro(monto: monto, cliente: nombre, fecha: fecha, isrRetenido: isr))
        }
        cerrar()
    }
}

#Preview {
    AgregarCobroView()
        .modelContainer(DatosDePrueba.contenedor)
}

/// Campo para escribir pesos: muestra "$" fijo y deja el texto libre mientras escribes,
/// sin reformatear ni mover el cursor.
struct CampoPesos: View {
    let titulo: String
    @Binding var texto: String
    var enfocado: FocusState<Bool>.Binding? = nil

    var body: some View {
        HStack(spacing: 4) {
            Text("$").foregroundStyle(texto.isEmpty ? Color.textoSecundario : Color.texto)
            campo
                .keyboardType(.decimalPad)
                .onChange(of: texto) { _, nuevo in
                    let limpio = Formato.limpiarPesos(nuevo)
                    if limpio != nuevo { texto = limpio }
                }
        }
    }

    @ViewBuilder private var campo: some View {
        if let enfocado {
            TextField(titulo, text: $texto).focused(enfocado)
        } else {
            TextField(titulo, text: $texto)
        }
    }
}
