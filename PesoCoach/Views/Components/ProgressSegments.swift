import SwiftUI

/// Segmentos de progreso lineal en barras discretas (guia-diseño.md §3).
/// - Hecho: `Palette.red`
/// - Actual: `Palette.red.opacity(0.55)`
/// - Pendiente: `white.opacity(0.16)`
struct ProgressSegments: View {
    let totalSegments: Int
    let currentStep: Int // 1-indexed (ej. paso 1 de 3)
    var height: CGFloat = 4
    var spacing: CGFloat = 6
    
    var body: some View {
        HStack(spacing: spacing) {
            ForEach(1...totalSegments, id: \.self) { index in
                Capsule(style: .continuous)
                    .fill(colorForSegment(at: index))
                    .frame(height: height)
            }
        }
    }
    
    private func colorForSegment(at index: Int) -> Color {
        if index < currentStep {
            return Palette.red
        } else if index == currentStep {
            return Palette.red.opacity(0.55)
        } else {
            return Color.white.opacity(0.16)
        }
    }
}

#Preview {
    ProgressSegments(totalSegments: 4, currentStep: 2)
        .padding()
        .background(Palette.ink)
}
