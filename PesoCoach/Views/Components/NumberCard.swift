import SwiftUI

/// Tarjeta de ajuste numérico (guia-diseño.md §3 NumberCard).
/// Activa = cristal con borde rojo y resplandor; resto = mate.
struct NumberCard: View {
    let title: String
    let formattedValue: String
    let unit: String
    var isSelected: Bool
    var onDecrement: () -> Void
    var onIncrement: () -> Void
    var onTap: () -> Void
    var onNumberTap: (() -> Void)? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: onTap) {
                Text(title.uppercased())
                    .font(.system(size: 12, weight: .semibold))
                    .tracking(0.8)
                    .foregroundStyle(isSelected ? Palette.redText : Palette.textSecondary)
            }
            .buttonStyle(.plain)
            
            Button(action: {
                if let onNumberTap = onNumberTap {
                    onNumberTap()
                } else {
                    onTap()
                }
            }) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(formattedValue)
                        .font(.system(size: 34, weight: .bold, design: .default))
                        .foregroundStyle(Palette.paper)
                        .tracking(-1.5)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    
                    Text(unit)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Palette.textSecondary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
                
                HStack(spacing: 8) {
                    Button(action: {
                        onTap()
                        onDecrement()
                    }) {
                        Image(systemName: "minus")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Palette.paper)
                            .frame(width: 34, height: 34)
                            .background(Color.white.opacity(0.08), in: Circle())
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .buttonRepeatBehavior(.enabled)
                    
                    Button(action: {
                        onTap()
                        onIncrement()
                    }) {
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Palette.paper)
                            .frame(width: 34, height: 34)
                            .background(Color.white.opacity(0.08), in: Circle())
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .buttonRepeatBehavior(.enabled)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(.ultraThinMaterial)
                } else {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(Palette.matte)
                }
            }
            .overlay {
                let shape = RoundedRectangle(cornerRadius: 22, style: .continuous)
                if isSelected {
                    shape.strokeBorder(Palette.red.opacity(0.95), lineWidth: 1.5)
                        .shadow(color: Palette.red.opacity(0.28), radius: 8, x: 0, y: 0)
                } else {
                    shape.strokeBorder(Color.white.opacity(0.06), lineWidth: 1)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                onTap()
            }
    }
}

#Preview {
    HStack {
        NumberCard(
            title: "Peso actual",
            formattedValue: "78,4",
            unit: "kg",
            isSelected: true,
            onDecrement: {},
            onIncrement: {},
            onTap: {}
        )
        NumberCard(
            title: "Altura",
            formattedValue: "178",
            unit: "cm",
            isSelected: false,
            onDecrement: {},
            onIncrement: {},
            onTap: {}
        )
    }
    .padding()
    .background(Palette.ink)
}
