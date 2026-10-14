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

/// Componente que renderiza un titular con una palabra destacada en cursiva color `blush`
/// según la regla §2.4 de guia-diseño.md.
/// Ejemplo: `SerifHeadline(text: "Hoy toca *pierna.*")`
struct SerifHeadline: View {
    let text: String
    var size: CGFloat = 48
    var textColor: Color = Palette.paper
    var highlightColor: Color = Palette.blush
    
    var body: some View {
        // Separa partes marcadas con asterisco para cursiva
        let parts = parseHighlightedText(text)
        
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            ForEach(0..<parts.count, id: \.self) { index in
                let part = parts[index]
                if part.isHighlighted {
                    Text(part.content)
                        .font(.screenHeadlineItalic(size: size))
                        .foregroundStyle(highlightColor)
                } else {
                    Text(part.content)
                        .font(.screenHeadline(size: size))
                        .foregroundStyle(textColor)
                }
            }
        }
        .tracking(-0.5)
        .lineSpacing(4)
    }
    
    private struct TextPart {
        let content: String
        let isHighlighted: Bool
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
