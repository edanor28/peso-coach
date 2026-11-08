import SwiftUI

/// Vista catálogo / galería de tokens y componentes visuales de PesoCoach.
/// Demuestra el fondo ambiental, glassmorphism nativo, tipografía con Instrument Serif,
/// paleta Burdeos y botones conforme a `guia-diseño.md`.
struct ThemePreview: View {
    @State private var sampleSelectedChip: Bool = true
    @State private var sampleGlassSelected: Bool = true
    
    var body: some View {
        ZStack {
            AmbientBackground()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    
                    // Encabezado
                    VStack(alignment: .leading, spacing: 8) {
                        Text("SISTEMA DE DISEÑO")
                            .font(.labelTag)
                            .tracking(1.2)
                            .foregroundStyle(Palette.redText)
                        
                        SerifHeadline(text: "Tokens & *componentes.*")
                        
                        Text("Dirección visual 'Burdeos' con glassmorphism sobre fondo ambiental.")
                            .font(.bodyText)
                            .foregroundStyle(Palette.textSecondary)
                    }
                    .padding(.top, 16)
                    
                    // 1. Tipografía
                    typographySection
                    
                    // 2. Paleta de colores
                    paletteSection
                    
                    // 3. Superficies (Cristal vs Mate)
                    surfacesSection
                    
                    // 4. Botones
                    buttonsSection
                    
                    // 5. Componentes base
                    componentsSection
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 60)
            }
        }
    }
    
    // MARK: - Secciones
    
    private var typographySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Tipografía")
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Titular de pantalla (Serif + cursiva blush):")
                    .font(.captionText)
                    .foregroundStyle(Palette.textTertiary)
                
                SerifHeadline(text: "Hoy toca *pierna.*")
                
                Text("Titular de tarjeta:")
                    .font(.captionText)
                    .foregroundStyle(Palette.textTertiary)
                
                Text("Pierna y glúteo")
                    .font(.cardHeadline())
                    .foregroundStyle(Palette.paper)
                
                Text("Peso protagonista (SF Pro Bold 76 pt):")
                    .font(.captionText)
                    .foregroundStyle(Palette.textTertiary)
                
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("78,4")
                        .font(.weightHero)
                        .foregroundStyle(Palette.paper)
                        .tracking(-3.5)
                    Text("kg")
                        .font(.statNumber(size: 28))
                        .foregroundStyle(Palette.textSecondary)
                }
                
                Text("Cuenta atrás (SF Pro Bold 68 pt monospace):")
                    .font(.captionText)
                    .foregroundStyle(Palette.textTertiary)
                
                Text("01:30")
                    .font(.countdown)
                    .foregroundStyle(Palette.paper)
                    .tracking(-3.0)
            }
            .matteCard()
        }
    }
    
    private var paletteSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Paleta 'Burdeos'")
            
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 95), spacing: 10)], spacing: 10) {
                colorSwatch("ink", Palette.ink, hex: "#0A0A0C")
                colorSwatch("matte", Palette.matte, hex: "#131418")
                colorSwatch("elevated", Palette.surfaceElevated, hex: "#1B1D24")
                colorSwatch("burgundy", Palette.burgundy, hex: "#9B111E")
                colorSwatch("red", Palette.red, hex: "#E63946")
                colorSwatch("redHi", Palette.redHi, hex: "#FF535B")
                colorSwatch("redDeep", Palette.redDeep, hex: "#9B111E")
                colorSwatch("redText", Palette.redText, hex: "#FF8576")
                colorSwatch("blush", Palette.blush, hex: "#F2B3A9")
                colorSwatch("champagne", Palette.champagne, hex: "#F3E5AB")
                colorSwatch("gold", Palette.gold, hex: "#E5C07B")
                colorSwatch("paper", Palette.paper, hex: "#F7F7F8")
                colorSwatch("secondary", Palette.textSecondary, hex: "#9E9EA7")
                colorSwatch("tertiary", Palette.textTertiary, hex: "#62646F")
            }
            .matteCard(padding: 14)
        }
    }
    
    private var surfacesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Superficies")
            
            // Tarjeta Hero en Cristal (.glassCard)
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Chip(text: "TU COACH", icon: "sparkles", style: .redTint)
                    Chip(text: "35 MIN", style: .neutral)
                    Spacer()
                    Text("CRISTAL HERO")
                        .font(.labelTag)
                        .foregroundStyle(Palette.textTertiary)
                }
                
                Text("Tarjeta flotante hero sobre manchas desenfocadas")
                    .font(.bodyMedium)
                    .foregroundStyle(Palette.paper)
            }
            .glassCard()
            
            // Tarjeta en Cristal Seleccionada (borde rojo y resplandor)
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Opción seleccionada")
                        .font(.buttonText)
                        .foregroundStyle(Palette.paper)
                    Text("Borde rojo 95% con resplandor")
                        .font(.captionText)
                        .foregroundStyle(Palette.textSecondary)
                }
                Spacer()
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(Palette.redHi)
            }
            .glassCard(cornerRadius: 22, padding: 18, isSelected: true)
            
            // Tarjeta Mate (.matteCard) para listas
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Superficie mate (listas y apoyo)")
                        .font(.buttonText)
                        .foregroundStyle(Palette.paper)
                    Spacer()
                    Text("MATE")
                        .font(.labelTag)
                        .foregroundStyle(Palette.textTertiary)
                }
                
                MatteDivider()
                
                HStack {
                    Text("Fila con divisor interno")
                        .font(.bodyText)
                        .foregroundStyle(Palette.textSecondary)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14))
                        .foregroundStyle(Palette.textTertiary)
                }
            }
            .matteCard()
        }
    }
    
    private var buttonsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Estilos de botón")
            
            Button("Empezar entrenamiento →") {}
                .buttonStyle(.primaryButton)
            
            Button("Rehacer la semana") {}
                .buttonStyle(.secondaryButton)
            
            Button("Eliminar cuenta y todos mis datos") {}
                .buttonStyle(.destructiveButton)
        }
    }
    
    private var componentsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Componentes de apoyo")
            
            // ProgressSegments
            VStack(alignment: .leading, spacing: 8) {
                Text("ProgressSegments (paso 2 de 3):")
                    .font(.captionText)
                    .foregroundStyle(Palette.textTertiary)
                ProgressSegments(totalSegments: 3, currentStep: 2)
            }
            .matteCard()
            
            // CoachTip
            CoachTip(tip: "Zancadas controladas. La rodilla delantera no debe sobrepasar la punta del pie.")
            
            // OptionChips
            HStack(spacing: 10) {
                OptionChip(title: "Mancuernas", isSelected: sampleSelectedChip) {
                    sampleSelectedChip.toggle()
                }
                OptionChip(title: "Barra", isSelected: !sampleSelectedChip) {
                    sampleSelectedChip.toggle()
                }
            }
        }
    }
    
    // MARK: - Helpers
    
    private func sectionHeader(_ title: String) -> some View {
        Text(title.uppercased())
            .font(.labelTag)
            .tracking(1.0)
            .foregroundStyle(Palette.redText)
    }
    
    private func colorSwatch(_ name: String, _ color: Color, hex: String) -> some View {
        VStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(color)
                .frame(height: 38)
                .overlay {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(Palette.borderSubtle, lineWidth: 1)
                }
            
            VStack(spacing: 2) {
                Text(name)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Palette.paper)
                Text(hex)
                    .font(.system(size: 9))
                    .foregroundStyle(Palette.textTertiary)
            }
        }
        .padding(6)
    }
}

#Preview {
    ThemePreview()
}
