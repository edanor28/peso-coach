import SwiftUI

/// Pantalla 16 · Confirmación al dejar una sesión en curso (docs/design/16-confirmar-dejar-sesion.jpg).
/// Hoja modal presentada al pulsar cerrar durante un entrenamiento activo.
/// Ofrece continuar, guardar el progreso realizado o descartar la sesión.
struct ConfirmDiscardSessionSheet: View {
    var workoutTitle: String
    var elapsedMinutes: Int
    var completedSets: Int
    
    var onResume: () -> Void
    var onFinishAndSave: () -> Void
    var onDiscard: () -> Void
    
    private var timeString: String {
        if elapsedMinutes <= 0 {
            return "menos de 1 minuto"
        } else if elapsedMinutes == 1 {
            return "1 minuto"
        } else {
            return "\(elapsedMinutes) minutos"
        }
    }
    
    private var setsString: String {
        if completedSets == 1 {
            return "1 serie completada"
        } else {
            return "\(completedSets) series completadas"
        }
    }
    
    var body: some View {
        VStack(spacing: 22) {
            // Asa de arrastre superior
            Capsule()
                .fill(Color.white.opacity(0.20))
                .frame(width: 38, height: 5)
                .padding(.top, 14)
            
            Spacer().frame(height: 10)
            
            // Titular serif
            SerifHeadline(text: "¿Dejar la *sesión?*", size: 38)
            
            // Descripción explicativa
            Text("Llevas \(timeString) y \(setsString) de \(workoutTitle). ¿Qué quieres hacer con el progreso de hoy?")
                .font(.bodyText)
                .foregroundStyle(Palette.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 16)
                
                Spacer()
                
                // Botones de acción vertical
                VStack(spacing: 12) {
                    // 1. Seguir entrenando
                    Button {
                        onResume()
                    } label: {
                        Text("Seguir entrenando")
                    }
                    .buttonStyle(.primaryButton)
                    
                    // 2. Terminar y guardar lo hecho
                    Button {
                        onFinishAndSave()
                    } label: {
                        Text("Terminar y guardar lo hecho")
                    }
                    .buttonStyle(.secondaryButton)
                    
                    // 3. Descartar sesión (contorno destructivo, nunca relleno)
                    Button {
                        onDiscard()
                    } label: {
                        Text("Descartar sesión")
                    }
                    .buttonStyle(.destructiveButton)
                }
                .padding(.bottom, 24)
        }
        .padding(.horizontal, 20)
        .background {
            AmbientBackground(
                topSpotOffset: CGSize(width: -60, height: -140),
                bottomSpotOffset: CGSize(width: 60, height: 140)
            )
        }
        .presentationDetents([.fraction(0.55), .medium])
        .presentationDragIndicator(.hidden)
    }
}

#Preview {
    ConfirmDiscardSessionSheet(
        workoutTitle: "Pierna y glúteo",
        elapsedMinutes: 12,
        completedSets: 4,
        onResume: {},
        onFinishAndSave: {},
        onDiscard: {}
    )
}

