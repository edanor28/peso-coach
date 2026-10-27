import SwiftUI

/// Botón primario de KINETIQ:
/// Cápsula con degradado Carmine Hyper-Red (redHi -> redDeep), borde specular de 1 px,
/// resplandor activo de 16 pt y texto de alta legibilidad Semibold 17 pt.
struct PrimaryButtonStyle: ButtonStyle {
    var isFullWidth: Bool = true
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.buttonText)
            .foregroundStyle(Palette.paper)
            .padding(.vertical, 16)
            .padding(.horizontal, 24)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .frame(minHeight: 54)
            .background {
                Capsule(style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Palette.redHi, Palette.redDeep],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .overlay {
                Capsule(style: .continuous)
                    .strokeBorder(Palette.paper.opacity(0.24), lineWidth: 1)
            }
            .shadow(color: Palette.red.opacity(0.50), radius: 16, x: 0, y: 8)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// Botón secundario de KINETIQ:
/// Cápsula de cristal ahumado: relleno de carbón satinado translúcido, borde arquitectónico borderStrong, texto paper.
struct SecondaryButtonStyle: ButtonStyle {
    var isFullWidth: Bool = true
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.buttonText)
            .foregroundStyle(Palette.paper)
            .padding(.vertical, 16)
            .padding(.horizontal, 24)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .frame(minHeight: 54)
            .background {
                Capsule(style: .continuous)
                    .fill(Palette.matte.opacity(0.65))
            }
            .overlay {
                Capsule(style: .continuous)
                    .strokeBorder(Palette.borderStrong, lineWidth: 1)
            }
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// Botón destructivo de KINETIQ:
/// Cápsula sin relleno, borde redText al 40%, texto redText.
/// NUNCA lleva relleno rojo (se reserva para acciones de avance primario).
struct DestructiveButtonStyle: ButtonStyle {
    var isFullWidth: Bool = true
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.buttonText)
            .foregroundStyle(Palette.redText)
            .padding(.vertical, 16)
            .padding(.horizontal, 24)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .frame(minHeight: 54)
            .background {
                Capsule(style: .continuous)
                    .fill(Color.clear)
            }
            .overlay {
                Capsule(style: .continuous)
                    .strokeBorder(Palette.redText.opacity(0.40), lineWidth: 1.5)
            }
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primaryButton: PrimaryButtonStyle { PrimaryButtonStyle() }
    static func primaryButton(isFullWidth: Bool) -> PrimaryButtonStyle {
        PrimaryButtonStyle(isFullWidth: isFullWidth)
    }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    static var secondaryButton: SecondaryButtonStyle { SecondaryButtonStyle() }
    static func secondaryButton(isFullWidth: Bool) -> SecondaryButtonStyle {
        SecondaryButtonStyle(isFullWidth: isFullWidth)
    }
}

extension ButtonStyle where Self == DestructiveButtonStyle {
    static var destructiveButton: DestructiveButtonStyle { DestructiveButtonStyle() }
    static func destructiveButton(isFullWidth: Bool) -> DestructiveButtonStyle {
        DestructiveButtonStyle(isFullWidth: isFullWidth)
    }
}
