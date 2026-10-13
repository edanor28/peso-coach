import SwiftUI

/// Cápsula interactiva de opción (multiselección o selección única).
/// Activa = tinte rojo con check SF Symbol; inactiva = neutro.
struct OptionChip: View {
    let title: String
    var isSelected: Bool
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Palette.redText)
                }
                
                Text(title)
                    .font(.bodyMedium)
                    .foregroundStyle(isSelected ? Palette.paper : Palette.textSecondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background {
                Capsule(style: .continuous)
                    .fill(isSelected ? Palette.chipRedBackground : Palette.chipNeutralBackground)
            }
            .overlay {
                Capsule(style: .continuous)
                    .strokeBorder(isSelected ? Palette.chipRedBorder : Palette.chipNeutralBorder, lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HStack {
        OptionChip(title: "Mancuernas", isSelected: true, action: {})
        OptionChip(title: "Barra olímpica", isSelected: false, action: {})
    }
    .padding()
    .background(Palette.ink)
}
