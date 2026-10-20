import SwiftUI

/// Fondo ambiental obligatorio para toda vista raíz (guia-diseño.md §2.2).
/// Negro cálido (`ink`) con manchas circulares estáticas desenfocadas de burdeos y rojo.
/// Mantiene el blur estático para garantizar 60/120 fps y dar base al glassmorphism.
struct AmbientBackground: View {
    var topSpotOffset: CGSize = CGSize(width: -100, height: -120)
    var bottomSpotOffset: CGSize = CGSize(width: 100, height: 220)
    var showThirdSpot: Bool = true
    var thirdSpotOffset: CGSize = CGSize(width: -70, height: 70)
    
    var body: some View {
        GeometryReader { _ in
            ZStack {
                // Fondo base negro cálido
                Palette.ink
                
                // Manchas decorativas aisladas del cálculo de layout mediante overlay + clipped
                Color.clear
                    .overlay {
                        ZStack {
                            // Mancha grande arriba (burgundy 90%)
                            Circle()
                                .fill(Palette.burgundy.opacity(0.90))
                                .frame(width: 440, height: 440)
                                .blur(radius: 110)
                                .offset(topSpotOffset)
                            
                            // Mancha media abajo (red 28%)
                            Circle()
                                .fill(Palette.red.opacity(0.28))
                                .frame(width: 340, height: 340)
                                .blur(radius: 125)
                                .offset(bottomSpotOffset)
                            
                            // Mancha pequeña opcional de apoyo
                            if showThirdSpot {
                                Circle()
                                    .fill(Palette.burgundy.opacity(0.45))
                                    .frame(width: 200, height: 200)
                                    .blur(radius: 90)
                                    .offset(thirdSpotOffset)
                            }
                        }
                    }
                    .clipped()
            }
        }
        .ignoresSafeArea()
    }
}

#Preview {
    AmbientBackground()
}
