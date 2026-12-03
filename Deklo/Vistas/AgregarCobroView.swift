import SwiftUI
import SwiftData

/// Hoja para registrar un cobro en pocos segundos.
struct AgregarCobroView: View {
    @Environment(\.modelContext) private var contexto
    @Environment(\.dismiss) private var cerrar

    @State private var monto: Decimal?
    @State private var cliente = ""
    @State private var fecha = Date.now
    @State private var huboRetencion = false
    @State private var retenido: Decimal?
    @FocusState private var montoEnfocado: Bool

    /// Tasa sugerida de retención cuando cobras a una empresa.
    /// PENDIENTE: confirmar con el SAT / contador antes de publicar.
    static let tasaRetencionSugerida: Decimal = 0.0125

    private var puedeGuardar: Bool { (monto ?? 0) > 0 }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Monto sin IVA", value: $monto, format: .currency(code: "MXN"))
                        .keyboardType(.decimalPad)
                        .font(.title2)
                        .focused($montoEnfocado)
                    TextField("Cliente (opcional)", text: $cliente)
                    DatePicker("Fecha", selection: $fecha, displayedComponents: .date)
                }

                Section {
                    Toggle("Me retuvieron ISR", isOn: $huboRetencion)
                        .onChange(of: huboRetencion) { _, activo in
                            if activo, retenido == nil, let monto {
                                retenido = CalculadoraRESICO.redondear(monto * Self.tasaRetencionSugerida)
                            }
                        }
                    if huboRetencion {
                        TextField("ISR retenido", value: $retenido, format: .currency(code: "MXN"))
                            .keyboardType(.decimalPad)
                    }
                } footer: {
                    if huboRetencion {
                        Text("Revisa el monto en tu factura o constancia de retención.")
                    }
                }
            }
            .navigationTitle("Nuevo cobro")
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
            .onAppear { montoEnfocado = true }
        }
        .presentationDetents([.medium, .large])
    }

    private func guardar() {
        guard let monto, monto > 0 else { return }
        let cobro = Cobro(
            monto: monto,
            cliente: cliente.trimmingCharacters(in: .whitespaces),
            fecha: fecha,
            isrRetenido: huboRetencion ? (retenido ?? 0) : 0
        )
        contexto.insert(cobro)
        cerrar()
    }
}

#Preview {
    AgregarCobroView()
        .modelContainer(DatosDePrueba.contenedor)
}
