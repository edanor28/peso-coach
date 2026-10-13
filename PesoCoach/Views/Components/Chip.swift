import SwiftUI

enum ChipStyle {
    case neutral
    case redTint
}

/// Chip en cápsula según guia-diseño.md §3:
/// - Neutro: blanco 8%, borde blanco 14%, texto paper
/// - Tinte rojo: relleno red 20%, borde red 55%, texto redText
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
        .foregroundStyle(style == .redTint ? Palette.redText : Palette.paper)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background {
            Capsule(style: .continuous)
                .fill(style == .redTint ? Palette.chipRedBackground : Palette.chipNeutralBackground)
        }
        .overlay {
            Capsule(style: .continuous)
                .strokeBorder(style == .redTint ? Palette.chipRedBorder : Palette.chipNeutralBorder, lineWidth: 1)
        }
    }
}

#Preview {
    HStack {
        Chip(text: "TU COACH", icon: "sparkles", style: .redTint)
        Chip(text: "35 MIN", style: .neutral)
    }
    .padding()
    .background(Palette.ink)
}
