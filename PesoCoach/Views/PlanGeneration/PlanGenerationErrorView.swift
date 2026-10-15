import SwiftUI

/// Pantalla 15 · Error al crear el plan (guia-diseño.md §4 Pantalla 15 y docs/design/15-error-plan.jpg).
/// Muestra un estado amigable si falla la conexión con el servicio de IA o Firestore,
/// conservando el progreso parcial y ofreciendo reintento.
struct PlanGenerationErrorView: View {
    var onRetry: () -> Void
    var onLater: () -> Void
    
    var body: some View {
        ZStack {
            AmbientBackground(
                topSpotOffset: CGSize(width: -100, height: -260),
                bottomSpotOffset: CGSize(width: 90, height: 240)
            )
            
            VStack(alignment: .leading, spacing: 22) {
                // Etiqueta superior
                Text("ALGO HA FALLADO")
                    .font(.labelTag)
                    .tracking(1.0)
                    .foregroundStyle(Palette.redText)
                    .padding(.top, 40)
                
                // Titular
                VStack(alignment: .leading, spacing: 6) {
                    SerifHeadline(text: "Se nos ha / *atascado.*")
                    
                    Text("Parece que se ha cortado la conexión. Tus datos están a salvo.")
                        .font(.bodyText)
                        .foregroundStyle(Palette.textSecondary)
                }
                
                // Chips con datos usados
                HStack(spacing: 8) {
                    Chip(text: "4 días/sem", style: .redTint)
                    Chip(text: "Perder grasa", style: .neutral)
                    Chip(text: "Intermedio", style: .neutral)
                }
                
                // Tarjeta de cristal: semana con estado del fallo
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("SEMANA EN CONSTRUCCIÓN")
                            .font(.labelTag)
                            .tracking(0.8)
                            .foregroundStyle(Palette.textSecondary)
                        Spacer()
                        Image(systemName: "exclamationmark.circle")
                            .font(.system(size: 13))
                            .foregroundStyle(Palette.redText)
                    }
                    
                    VStack(spacing: 12) {
                        dayStatusRow(day: "DÍA 1", title: "Pierna y glúteo", status: .success)
                        MatteDivider()
                        dayStatusRow(day: "DÍA 2", title: "Torso y empuje", status: .failed)
                        MatteDivider()
                        dayStatusRow(day: "DÍA 3", title: "Tracción y core", status: .pending)
                        MatteDivider()
                        dayStatusRow(day: "DÍA 4", title: "Cuerpo completo y acondicionamiento", status: .pending)
                    }
                    
                    // Aviso de guardado parcial
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.shield")
                            .font(.system(size: 13))
                            .foregroundStyle(Palette.redText)
                        
                        Text("Guardamos lo que ya estaba hecho.")
                            .font(.captionText)
                            .foregroundStyle(Palette.textSecondary)
                    }
                    .padding(.top, 4)
                }
                .glassCard(cornerRadius: 26, padding: 20)
                
                Spacer()
                
                // Acciones
                VStack(spacing: 12) {
                    Button("Reintentar") {
                        onRetry()
                    }
                    .buttonStyle(.primaryButton)
                    
                    Button("Volver más tarde") {
                        onLater()
                    }
                    .font(.buttonText)
                    .foregroundStyle(Palette.textSecondary)
                    .padding(.vertical, 10)
                }
                .padding(.bottom, 24)
            }
            .padding(.horizontal, 20)
        }
    }
    
    private func dayStatusRow(day: String, title: String, status: RowStatus) -> some View {
        HStack(spacing: 12) {
            Text(day)
                .font(.system(size: 11, weight: .bold))
                .tracking(0.6)
                .foregroundStyle(Palette.redText)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Palette.red.opacity(0.18), in: RoundedRectangle(cornerRadius: 6))
            
            Text(title)
                .font(.bodyMedium)
                .foregroundStyle(status == .pending ? Palette.textTertiary : Palette.paper)
            
            Spacer()
            
            switch status {
            case .success:
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Palette.red)
            case .failed:
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(Palette.redText)
                    Text("Error")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Palette.redText)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Palette.red.opacity(0.2), in: Capsule())
            case .pending:
                Text("Pendiente")
                    .font(.captionText)
                    .foregroundStyle(Palette.textTertiary)
            }
        }
    }
    
    private enum RowStatus {
        case success
        case failed
        case pending
    }
}

#Preview {
    PlanGenerationErrorView(onRetry: {}, onLater: {})
}

