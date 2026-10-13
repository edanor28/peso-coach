import SwiftUI

/// Modificador para contenedor de cristal (Glassmorphism nativo)
/// según guia-diseño.md §2.3 y CONVENCIONES.md §2.
struct GlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 28
    var padding: CGFloat = 20
    var isSelected: Bool = false
    
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        
        content
            .padding(padding)
            .background {
                if reduceTransparency {
                    shape.fill(Palette.matte)
                } else {
                    shape.fill(.ultraThinMaterial)
                    shape.fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.15),
                                Color.white.opacity(0.05)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                }
            }
            .overlay {
                if isSelected {
                    // Variante seleccionada: borde rojo + resplandor suave
                    shape.strokeBorder(Palette.red.opacity(0.95), lineWidth: 1.5)
                        .shadow(color: Palette.red.opacity(0.28), radius: 8, x: 0, y: 0)
                } else {
                    // Borde degradado diagonal
                    shape.strokeBorder(
                        LinearGradient(
                            stops: [
                                .init(color: Color.white.opacity(0.40), location: 0.0),
                                .init(color: Color.white.opacity(0.06), location: 0.5),
                                .init(color: Color.white.opacity(0.18), location: 1.0)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
                }
            }
            .shadow(color: Color.black.opacity(0.30), radius: 14, x: 0, y: 10)
    }
}

/// Modificador para superficie mate según guia-diseño.md §2.3
struct MatteCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 22
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        
        content
            .padding(padding)
            .background(Palette.matte, in: shape)
            .overlay {
                shape.strokeBorder(Color.white.opacity(0.06), lineWidth: 1)
            }
    }
}

/// Divisor estándar de 1 pt para listas dentro de MatteCard
struct MatteDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.white.opacity(0.07))
            .frame(height: 1)
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 28, padding: CGFloat = 20, isSelected: Bool = false) -> some View {
        modifier(GlassCardModifier(cornerRadius: cornerRadius, padding: padding, isSelected: isSelected))
    }

    func matteCard(cornerRadius: CGFloat = 22, padding: CGFloat = 16) -> some View {
        modifier(MatteCardModifier(cornerRadius: cornerRadius, padding: padding))
    }
}
