import SwiftUI

enum ChipStyle {
    case neutral
    case redTint
    case champagneTint
}

/// Chip en cápsula según la dirección de arte KINETIQ:
/// - Neutro: blanco 6%, borde borderSubtle, texto paper
/// - Tinte rojo: relleno Carmine 18%, borde Carmine 50%, texto redText
/// - Tinte champagne: relleno Champagne 14%, borde Champagne 40%, texto champagne
struct Chip: View {
    let text: String
    var icon: String? = nil
    var style: ChipStyle = .neutral
    
    var body: some View {
        HStack(spacing: 5) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
            }
            Text(text)
                .font(.labelTag)
                .tracking(0.6)
        }
        .foregroundStyle(textColor)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background {
            Capsule(style: .continuous)
                .fill(backgroundColor)
        }
        .overlay {
            Capsule(style: .continuous)
                .strokeBorder(borderColor, lineWidth: 1)
        }
    }
    
    private var textColor: Color {
        switch style {
        case .neutral:
            return Palette.paper
        case .redTint:
            return Palette.redText
        case .champagneTint:
            return Palette.champagne
        }
    }
    
    private var backgroundColor: Color {
        switch style {
        case .neutral:
            return Palette.chipNeutralBackground
        case .redTint:
            return Palette.chipRedBackground
        case .champagneTint:
            return Palette.chipChampagneBackground
        }
    }
    
    private var borderColor: Color {
        switch style {
        case .neutral:
            return Palette.chipNeutralBorder
        case .redTint:
            return Palette.chipRedBorder
        case .champagneTint:
            return Palette.chipChampagneBorder
        }
    }
}

#Preview {
    HStack {
        Chip(text: "COACH IA", icon: "sparkles", style: .champagneTint)
        Chip(text: "35 MIN", style: .neutral)
        Chip(text: "ALTO VOLUMEN", style: .redTint)
    }
    .padding()
    .background(Palette.ink)
}
