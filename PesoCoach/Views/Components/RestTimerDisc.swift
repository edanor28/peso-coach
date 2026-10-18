import SwiftUI

/// Disco de cristal con cuenta atrás circular (guia-diseño.md §3 RestTimerDisc).
/// Diámetro 264 pt, anillo de 10 pt de grosor en `redHi`, cuenta atrás en SF Pro Bold 68 pt.
struct RestTimerDisc: View {
    let remainingSeconds: Int
    let totalSeconds: Int
    
    private var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return Double(remainingSeconds) / Double(max(1, totalSeconds))
    }
    
    private var formattedTime: String {
        let mins = remainingSeconds / 60
        let secs = remainingSeconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
    
    var body: some View {
        ZStack {
            // Fondo circular de cristal
            Circle()
                .fill(.ultraThinMaterial)
                .frame(width: 264, height: 264)
                .overlay {
                    Circle()
                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                }
                .shadow(color: Color.black.opacity(0.35), radius: 20, x: 0, y: 10)
            
            // Anillo base apagado
            Circle()
                .stroke(Color.white.opacity(0.08), lineWidth: 10)
                .frame(width: 236, height: 236)
            
            // Anillo activo de progreso
            Circle()
                .trim(from: 0, to: CGFloat(progress))
                .stroke(
                    LinearGradient(
                        colors: [Palette.redHi, Palette.red],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 10, lineCap: .round)
                )
                .frame(width: 236, height: 236)
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.2), value: remainingSeconds)
            
            // Textos centrales
            VStack(spacing: 4) {
                Text(formattedTime)
                    .font(.countdown)
                    .foregroundStyle(Palette.paper)
                    .tracking(-3.0)
                
                Text("de \(formatTotal(totalSeconds))")
                    .font(.captionText)
                    .foregroundStyle(Palette.textSecondary)
            }
        }
        .frame(width: 264, height: 264)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Temporizador de descanso: quedan \(remainingSeconds) segundos de \(totalSeconds)")
    }
    
    private func formatTotal(_ seconds: Int) -> String {
        let mins = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}

#Preview {
    ZStack {
        AmbientBackground()
        RestTimerDisc(remainingSeconds: 42, totalSeconds: 90)
    }
}
