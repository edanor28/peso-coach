import SwiftUI

/// Pantalla 17 · Confirmación de eliminación de cuenta y borrado RGPD (docs/design/17-confirmar-eliminar-cuenta.jpg).
/// Exige confirmación explícita escribiendo "ELIMINAR", ofrece exportación previa de datos (RGPD)
/// y ejecuta el borrado definitivo de todos los datos en Firestore y Firebase Auth.
struct ConfirmDeleteAccountSheet: View {
    var onCancel: () -> Void
    var onConfirmDelete: () -> Void
    var onExportData: () -> Void
    
    @State private var confirmationText: String = ""
    
    private var isConfirmed: Bool {
        confirmationText.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() == "ELIMINAR"
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Asa superior de arrastre
                Capsule()
                    .fill(Color.white.opacity(0.20))
                    .frame(width: 38, height: 5)
                    .padding(.top, 14)
                
                Spacer().frame(height: 6)
                
                // Titular serif
                SerifHeadline(text: "Eliminar tu *cuenta*", size: 36)
                
                // Texto explicativo de consecuencias
                Text("Se borrarán de forma inmediata tu perfil, planes semanales, sesiones registradas e historial de peso. Esta acción es definitiva y no se puede deshacer.")
                    .font(.bodyText)
                    .foregroundStyle(Palette.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 14)
                
                // Campo de texto de confirmación
                VStack(alignment: .leading, spacing: 8) {
                    Text("ESCRIBE ELIMINAR PARA CONFIRMAR")
                        .font(.labelTag)
                        .tracking(0.8)
                        .foregroundStyle(Palette.textSecondary)
                    
                    TextField("ELIMINAR", text: $confirmationText)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Palette.paper)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.characters)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color.white.opacity(0.06))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .strokeBorder(isConfirmed ? Palette.redText.opacity(0.6) : Color.white.opacity(0.12), lineWidth: 1)
                                }
                        )
                }
                .padding(.horizontal, 4)
                .padding(.top, 6)
                
                // Acciones
                VStack(spacing: 12) {
                    // 1. Mejor no, conservar mi cuenta (Secondary button neutral)
                    Button {
                        onCancel()
                    } label: {
                        Text("Mejor no, conservar mi cuenta")
                    }
                    .buttonStyle(.secondaryButton)
                    
                    // 2. Eliminar definitivamente (Contorno destructivo reactivo)
                    Button {
                        if isConfirmed {
                            onConfirmDelete()
                        }
                    } label: {
                        Text("Eliminar definitivamente")
                    }
                    .buttonStyle(.destructiveButton)
                    .background {
                        if isConfirmed {
                            Capsule().fill(Palette.burgundy.opacity(0.40))
                        }
                    }
                    .opacity(isConfirmed ? 1.0 : 0.35)
                    .disabled(!isConfirmed)
                    .animation(.easeInOut(duration: 0.2), value: isConfirmed)
                    
                    // 3. Exportar mis datos primero (Derecho de portabilidad RGPD)
                    Button {
                        onExportData()
                    } label: {
                        Text("Exportar mis datos primero")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(Palette.blush)
                            .padding(.vertical, 8)
                            .frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
            .padding(.horizontal, 20)
        }
        .scrollDismissesKeyboard(.interactively)
        .background {
            AmbientBackground(
                topSpotOffset: CGSize(width: -60, height: -140),
                bottomSpotOffset: CGSize(width: 60, height: 140)
            )
        }
        .presentationDetents([.fraction(0.85), .large])
        .presentationDragIndicator(.hidden)
    }
}

#Preview {
    ConfirmDeleteAccountSheet(
        onCancel: {},
        onConfirmDelete: {},
        onExportData: {}
    )
}
