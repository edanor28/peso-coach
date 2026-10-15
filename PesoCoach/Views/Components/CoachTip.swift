import SwiftUI

/// Tarjeta de consejo del Coach IA (guia-diseño.md §3).
/// Relleno burgundy al 40%, borde red al 30%, etiqueta TU COACH en redText.
struct CoachTip: View {
    let tip: String
    var cornerRadius: CGFloat = 20
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Palette.redText)
                
                Text("TU COACH")
                    .font(.labelTag)
                    .tracking(1.0)
                    .foregroundStyle(Palette.redText)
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
                .fill(Palette.burgundy.opacity(0.40))
        }
        .overlay {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(Palette.red.opacity(0.30), lineWidth: 1)
        }
    }
}

#Preview {
    CoachTip(tip: "Zancadas controladas. La rodilla delantera no pasa de la punta del pie.")
        .padding()
        .background(Palette.ink)
}
