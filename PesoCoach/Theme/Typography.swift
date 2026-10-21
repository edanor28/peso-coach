import SwiftUI

enum AppFont {
    static let serifRegular = "InstrumentSerif-Regular"
    static let serifItalic = "InstrumentSerif-Italic"
}

extension Font {
    /// Titular de pantalla en Instrument Serif Regular (46-50 pt) con Dynamic Type
    static func screenHeadline(size: CGFloat = 48) -> Font {
        .custom(AppFont.serifRegular, size: size, relativeTo: .largeTitle)
    }
    
    /// Titular en cursiva en Instrument Serif Italic (46-50 pt) con Dynamic Type
    static func screenHeadlineItalic(size: CGFloat = 48) -> Font {
        .custom(AppFont.serifItalic, size: size, relativeTo: .largeTitle)
    }
    
    /// Titular de tarjeta hero en Instrument Serif Regular (34-36 pt) con Dynamic Type
    static func cardHeadline(size: CGFloat = 36) -> Font {
        .custom(AppFont.serifRegular, size: size, relativeTo: .title)
    }
    
    /// Cifra de peso protagonista (SF Pro Bold 76 pt)
    static let weightHero: Font = .system(size: 76, weight: .bold, design: .default)
    
    /// Cuenta atrás del temporizador (SF Pro Bold 68 pt)
    static let countdown: Font = .system(size: 68, weight: .bold, design: .default).monospacedDigit()
    
    /// Cifras destacadas y métricas (SF Pro Bold 28-32 pt)
    static func statNumber(size: CGFloat = 30) -> Font {
        .system(size: size, weight: .bold, design: .default)
    }
    
    /// Título de sección (SF Pro Semibold 20 pt)
    static let sectionTitle: Font = .system(size: 20, weight: .semibold, design: .default)
    
    /// Título de fila o texto de botón (SF Pro Semibold 16-17 pt)
    static let buttonText: Font = .system(size: 17, weight: .semibold, design: .default)
    
    /// Cuerpo de texto primario (SF Pro Regular 16 pt)
    static let bodyText: Font = .system(size: 16, weight: .regular, design: .default)
    
    /// Cuerpo de texto medio (SF Pro Medium 15 pt)
    static let bodyMedium: Font = .system(size: 15, weight: .medium, design: .default)
    
    /// Etiqueta / Tag en mayúsculas (SF Pro Semibold 11 pt)
    static let labelTag: Font = .system(size: 11, weight: .semibold, design: .default)
    
    /// Pie de página / texto de apoyo (SF Pro Regular 13 pt)
    static let captionText: Font = .system(size: 13, weight: .regular, design: .default)
}

/// Componente que renderiza un titular con una sola palabra destacada en cursiva color `blush`
/// según la regla §2.4 de guia-diseño.md (exclusivamente la última palabra del titular).
/// Ejemplo: `SerifHeadline(text: "Hoy toca *pierna.*")`
struct SerifHeadline: View {
    let text: String
    var size: CGFloat = 48
    var textColor: Color = Palette.paper
    var highlightColor: Color = Palette.blush
    
    /// Formatea cualquier cadena para que destaque únicamente la última palabra en cursiva blush (§2.4)
    static func highlightingLastWord(_ rawText: String) -> String {
        let cleanText = rawText.replacingOccurrences(of: "*", with: "").trimmingCharacters(in: .whitespacesAndNewlines)
        let words = cleanText.split(separator: " ").map(String.init)
        guard words.count > 1, let last = words.last else {
            return "*\(cleanText)*"
        }
        let rest = words.dropLast().joined(separator: " ")
        return "\(rest) *\(last)*"
    }
    
    var body: some View {
        // Asegura que si la cadena tiene asteriscos envolviendo varias palabras, solo la última palabra esté en cursiva
        let normalizedText = Self.normalizeItalicWords(text)
        let parts = parseHighlightedText(normalizedText)
        
        parts.reduce(Text("")) { accumulated, part in
            let font: Font = part.isHighlighted ? .screenHeadlineItalic(size: size) : .screenHeadline(size: size)
            let color: Color = part.isHighlighted ? highlightColor : textColor
            return accumulated + Text(part.content)
                .font(font)
                .foregroundColor(color)
        }
        .tracking(-0.5)
        .lineSpacing(4)
        .lineLimit(2)
        .minimumScaleFactor(0.85)
        .fixedSize(horizontal: false, vertical: true)
    }
    
    private struct TextPart {
        let content: String
        let isHighlighted: Bool
    }
    
    private static func normalizeItalicWords(_ input: String) -> String {
        guard input.contains("*") else {
            return highlightingLastWord(input)
        }
        let parts = input.components(separatedBy: "*")
        var result = ""
        for (idx, comp) in parts.enumerated() {
            if idx % 2 == 1 {
                // Fragmento en cursiva: si contiene espacios (múltiples palabras), solo la última queda en cursiva
                let words = comp.split(separator: " ").map(String.init)
                if words.count > 1 {
                    let normalPart = words.dropLast().joined(separator: " ")
                    let italicPart = words.last ?? ""
                    result += "\(normalPart) *\(italicPart)*"
                } else {
                    result += "*\(comp)*"
                }
            } else {
                result += comp
            }
        }
        return result
    }
    
    private func parseHighlightedText(_ input: String) -> [TextPart] {
        var results: [TextPart] = []
        let components = input.components(separatedBy: "*")
        for (idx, comp) in components.enumerated() {
            guard !comp.isEmpty else { continue }
            // Los índices impares corresponden al texto entre asteriscos
            let isHighlighted = (idx % 2 == 1)
            results.append(TextPart(content: comp, isHighlighted: isHighlighted))
        }
        return results
    }
}


/// Devuelve el texto recibido asegurando que únicamente la última palabra esté envuelta en asteriscos para su renderizado en cursiva con SerifHeadline (§2.4). Si solo hay una palabra, la marca entera.
func serifHighlightedLastWord(_ text: String) -> String {
    let cleanText = text.replacingOccurrences(of: "*", with: "").trimmingCharacters(in: .whitespacesAndNewlines)
    let words = cleanText.split(separator: " ").map(String.init)
    guard words.count > 1, let last = words.last else {
        return "*\(cleanText)*"
    }
    let rest = words.dropLast().joined(separator: " ")
    return "\(rest) *\(last)*"
}
