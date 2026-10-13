import SwiftUI

extension Color {
    init(hex: UInt32, opacity: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: opacity
        )
    }
}

/// Paleta oficial "Burdeos" de PesoCoach (guia-diseño.md §2.1).
/// Prohibido usar verde, índigo o azul. Todo color sale de esta estructura.
enum Palette {
    // Fondos y superficies
    static let ink = Color(hex: 0x191211)
    static let matte = Color(hex: 0x241A19)
    
    // Marca y acentos
    static let burgundy = Color(hex: 0x6D001A)
    static let red = Color(hex: 0xC7372C)
    static let redHi = Color(hex: 0xE24A3B)
    static let redDeep = Color(hex: 0xB02A22)
    static let redText = Color(hex: 0xFF8576)
    static let blush = Color(hex: 0xF2B3A9)
    
    // Tipografía
    static let paper = Color(hex: 0xF4F1EC)
    static let textSecondary = Color(hex: 0xA6A29C)
    static let textTertiary = Color(hex: 0x77736E)
    
    // Grises cálidos de detalle
    static let grayDark = Color(hex: 0x4A4743)
    static let grayMedium = Color(hex: 0x94938F)
    static let grayLight = Color(hex: 0xD6D7D2)
    
    // Utilidades de color semánticas
    static let chipRedBackground = red.opacity(0.20)
    static let chipRedBorder = red.opacity(0.55)
    static let chipNeutralBackground = Color.white.opacity(0.08)
    static let chipNeutralBorder = Color.white.opacity(0.14)
}
