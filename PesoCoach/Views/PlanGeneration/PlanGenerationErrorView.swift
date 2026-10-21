import SwiftUI

/// Pantalla 15 · Error al crear el plan (guia-diseño.md §4 Pantalla 15 y docs/design/15-error-plan.jpg).
/// Muestra un estado amigable si falla la conexión con el servicio de IA o Firestore,
/// conservando el progreso parcial y ofreciendo reintento con datos reales del perfil.
struct PlanGenerationErrorView: View {
    @Environment(\.services) private var services
    
    var profile: UserProfile? = nil
    var error: AppError? = nil
    var completedDays: Int = 0
    var onRetry: () -> Void
    var onLater: () -> Void
    
    private var resolvedProfile: UserProfile {
        profile ?? services.auth.currentUser ?? UserProfile.mockEduardo
    }
    
    private var daysText: String {
        "\(resolvedProfile.daysPerWeek) días/sem"
    }
    
    private var goalText: String {
        resolvedProfile.primaryGoal.rawValue
    }
    
    private var experienceText: String {
        resolvedProfile.experienceLevel.rawValue
    }
    
    private var trainingTitles: [String] {
        let onlyBw = resolvedProfile.availableEquipment.contains("Solo peso corporal") || resolvedProfile.availableEquipment.isEmpty
        if onlyBw {
            return [
                "Piernas y glúteos peso corporal",
                "Empuje y core",
                "Acondicionamiento metabólico",
                "Tracción y espalda funcional",
                "Circuito alta intensidad",
                "Movilidad y resistencia"
            ]
        } else {
            return [
                "Pierna y glúteo",
                "Torso y empuje",
                "Cuerpo completo y fuerza",
                "Tracción y core",
                "Cuerpo completo y acondicionamiento",
                "Torso y brazos"
            ]
        }
    }
    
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
                
                // Titular sin barra literal
                VStack(alignment: .leading, spacing: 6) {
                    SerifHeadline(text: "Se nos ha *atascado.*")
                    
                    Text(error?.planErrorSubtitle ?? "No hemos podido crear tu plan. Inténtalo de nuevo.")
                        .font(.bodyText)
                        .foregroundStyle(Palette.textSecondary)
                }
                
                // Chips con datos reales del perfil que falló
                HStack(spacing: 8) {
                    Chip(text: daysText, style: .redTint)
                    Chip(text: goalText, style: .neutral)
                    Chip(text: experienceText, style: .neutral)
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
                    
                    let totalDays = min(6, max(2, resolvedProfile.daysPerWeek))
                    VStack(spacing: 12) {
                        ForEach(0..<totalDays, id: \.self) { idx in
                            let dayNum = idx + 1
                            let title = (idx < trainingTitles.count) ? trainingTitles[idx] : "Entrenamiento \(dayNum)"
                            let status: RowStatus = idx < completedDays ? .success : (idx == completedDays ? .failed : .pending)
                            dayStatusRow(day: "DÍA \(dayNum)", title: title, status: status)
                            
                            if idx < totalDays - 1 {
                                MatteDivider()
                            }
                        }
                    }
                    
                    // Aviso de guardado parcial (solo si se completó algún día)
                    if completedDays > 0 {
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
                .fixedSize()
            
            Text(title)
                .font(.bodyMedium)
                .foregroundStyle(status == .pending ? Palette.textTertiary : Palette.paper)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
                .layoutPriority(1)
            
            Spacer(minLength: 8)
            
            switch status {
            case .success:
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Palette.red)
                    .fixedSize()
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
                .fixedSize()
            case .pending:
                Text("Pendiente")
                    .font(.captionText)
                    .foregroundStyle(Palette.textTertiary)
                    .fixedSize()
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
