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

/// Paleta oficial "Obsidian Carmine & Champagne Platinum" de KINETIQ.
/// Fondo Obsidian puro OLED (#0A0A0C), superficies en carbón satinado (#131418),
/// acentos en Carmine Hyper-Red (#E63946) y presencia del Coach IA en Champagne Platinum (#F3E5AB).
/// Prohibido usar hex o colores del sistema en las vistas; todo color sale de esta estructura.
enum Palette {
    // Fondos y superficies (Z-Axis Hierarchy)
    static let ink = Color(hex: 0x0A0A0C)             // Obsidian puro OLED (Z-0)
    static let matte = Color(hex: 0x131418)           // Carbón satinado para tarjetas y listas (Z-1)
    static let surfaceElevated = Color(hex: 0x1B1D24) // Controles interactivos y cápsulas (Z-2)
    static let surfaceGlass = Color(hex: 0x1E2028)    // Smoked glass para sheets y modales (Z-3)
    
    // Bordes arquitectónicos
    static let borderSubtle = Color(hex: 0x1C1E26)
    static let borderStrong = Color(hex: 0x2D303D)
    
    // Marca y acentos primarios (Carmine & Crimson)
    static let burgundy = Color(hex: 0x9B111E)        // Crimson deep para halos y fondos oscuros
    static let red = Color(hex: 0xE63946)             // Carmine Hyper-Red para CTAs y estados activos
    static let redHi = Color(hex: 0xFF535B)           // Carmine brillante para degradados superiores
    static let redDeep = Color(hex: 0x9B111E)         // Carmine profundo para degradados inferiores
    static let redText = Color(hex: 0xFF8576)         // Texto carmín de alto contraste sobre oscuro
    static let blush = Color(hex: 0xF2B3A9)           // Tono carne sutil para cursivas editoriales
    
    // Acentos secundarios de IA y Telemetría (Champagne & Molten Gold)
    static let champagne = Color(hex: 0xF3E5AB)       // Champagne Platinum para Coach IA y badges de técnica
    static let gold = Color(hex: 0xE5C07B)            // Oro fundido para PRs, tonelaje y récords
    static let goldDark = Color(hex: 0x564400)        // Contenedor de contraste para badges oro
    
    // Tipografía y texto
    static let paper = Color(hex: 0xF7F7F8)           // Seda óptica blanco de máximo contraste
    static let textSecondary = Color(hex: 0x9E9EA7)   // Plata pizarra para subtítulos y metadatos
    static let textTertiary = Color(hex: 0x62646F)    // Titanio silenciado para marcas de tiempo
    
    // Grises cálidos de detalle
    static let grayDark = Color(hex: 0x22252E)
    static let grayMedium = Color(hex: 0x62646F)
    static let grayLight = Color(hex: 0xC4C7D0)
    
    // Utilidades semánticas
    static let chipRedBackground = red.opacity(0.18)
    static let chipRedBorder = red.opacity(0.50)
    static let chipNeutralBackground = paper.opacity(0.06)
    static let chipNeutralBorder = paper.opacity(0.12)
    static let chipChampagneBackground = champagne.opacity(0.14)
    static let chipChampagneBorder = champagne.opacity(0.40)
}
