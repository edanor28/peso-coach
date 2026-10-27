import SwiftUI

/// Fondo ambiental obligatorio para toda vista raíz (guia-diseño.md §2.2).
/// Obsidian puro OLED (`ink` #0A0A0C) con manchas circulares estáticas desenfocadas de crimson profundo y carmine,
/// más un sutil halo champagne de presencia para el Coach IA.
/// Mantiene el blur estático para garantizar 60/120 fps y dar base al glassmorphism nativo.
struct AmbientBackground: View {
    var topSpotOffset: CGSize = CGSize(width: -100, height: -120)
    var bottomSpotOffset: CGSize = CGSize(width: 100, height: 220)
    var showThirdSpot: Bool = true
    var thirdSpotOffset: CGSize = CGSize(width: -70, height: 70)
    
    var body: some View {
        Palette.ink
            .overlay {
                ZStack {
                    // Mancha grande superior (Crimson Deep #9B111E al 85%)
                    Circle()
                        .fill(Palette.burgundy.opacity(0.85))
                        .frame(width: 440, height: 440)
                        .blur(radius: 110)
                        .offset(topSpotOffset)
                    
                    // Mancha media inferior (Carmine Hyper-Red #E63946 al 24%)
                    Circle()
                        .fill(Palette.red.opacity(0.24))
                        .frame(width: 340, height: 340)
                        .blur(radius: 125)
                        .offset(bottomSpotOffset)
                    
                    // Mancha pequeña de apoyo central
                    if showThirdSpot {
                        Circle()
                            .fill(Palette.burgundy.opacity(0.40))
                            .frame(width: 200, height: 200)
                            .blur(radius: 90)
                            .offset(thirdSpotOffset)
                        
                        // Micro halo cálido de champagne para la IA en el cuadrante superior derecho
                        Circle()
                            .fill(Palette.champagne.opacity(0.06))
                            .frame(width: 240, height: 160)
                            .blur(radius: 80)
                            .offset(x: 120, y: -80)
                    }
                }
            }
            .clipped()
            .ignoresSafeArea()
    }
}

#Preview {
    AmbientBackground()
}
