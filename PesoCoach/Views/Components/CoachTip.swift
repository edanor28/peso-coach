import SwiftUI

/// Tarjeta de consejo del Coach IA KINETIQ.
/// Fondo carbón satinado con halo de crimson, borde sutil arquitectónico y presencia en Champagne Platinum.
struct CoachTip: View {
    let tip: String
    var cornerRadius: CGFloat = 20
    var coachName: String = "COACH IA"
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Palette.champagne)
                
                Text(coachName)
                    .font(.labelTag)
                    .tracking(1.0)
                    .foregroundStyle(Palette.champagne)
                
                Spacer()
                
                // Micro-badge de estado activo
                Circle()
                    .fill(Palette.champagne)
                    .frame(width: 4, height: 4)
            }
            
            Text(tip)
                .font(.bodyMedium)
                .foregroundStyle(Palette.paper)
                .lineSpacing(3)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(Palette.matte)
                .overlay {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(Palette.burgundy.opacity(0.18))
                }
        }
        .overlay {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(Palette.borderStrong, lineWidth: 1)
        }
    }
}

#Preview {
    CoachTip(tip: "Zancadas controladas. La rodilla delantera no pasa de la punta del pie.")
        .padding()
        .background(Palette.ink)
}
