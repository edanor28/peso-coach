import SwiftUI

/// Pantalla 12 · Hoja Registrar peso (guia-diseño.md §4 Pantalla 12 y docs/design/12-registrar-peso.png).
struct RegisterWeightSheet: View {
    @Environment(\.services) private var services
    @Binding var isPresented: Bool
    
    @State private var weight: Double = 78.4
    
    var body: some View {
        ZStack {
            AmbientBackground(
                topSpotOffset: CGSize(width: -80, height: -180),
                bottomSpotOffset: CGSize(width: 80, height: 180)
            )
            
            VStack(spacing: 24) {
                // Asa superior
                Capsule()
                    .fill(Color.white.opacity(0.20))
                    .frame(width: 38, height: 5)
                    .padding(.top, 14)
                
                // Encabezado
                HStack {
                    SerifHeadline(text: "Registrar *peso*", size: 36)
                    Spacer()
                    Chip(text: "Hoy · 14 oct", style: .neutral)
                }
                .padding(.top, 4)
                
                // Cifra central grande
                VStack(spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(String(format: "%.1f", weight).replacingOccurrences(of: ".", with: ","))
                            .font(.system(size: 84, weight: .bold, design: .default))
                            .foregroundStyle(Palette.paper)
                            .tracking(-4)
                        
                        Text("kg")
                            .font(.statNumber(size: 32))
                            .foregroundStyle(Palette.textSecondary)
                    }
                    
                    Text("−0,3 kg desde el último registro")
                        .font(.captionText)
                        .foregroundStyle(Palette.redText)
                }
                .padding(.vertical, 16)
                
                // Regla interactiva simulada
                VStack(spacing: 8) {
                    ZStack(alignment: .center) {
                        // Marcas de la regla
                        HStack(spacing: 8) {
                            ForEach(0..<25, id: \.self) { i in
                                Rectangle()
                                    .fill(i == 12 ? Palette.redHi : Color.white.opacity(i % 5 == 0 ? 0.40 : 0.15))
                                    .frame(width: i == 12 ? 3 : (i % 5 == 0 ? 2 : 1), height: i == 12 ? 46 : (i % 5 == 0 ? 32 : 18))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        
                        // Selector central
                        Circle()
                            .fill(Palette.redHi)
                            .frame(width: 8, height: 8)
                            .offset(y: -28)
                    }
                    
                    // Botones de microajuste rápido
                    HStack(spacing: 24) {
                        Button("−0,1 kg") {
                            weight = max(30, weight - 0.1)
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Palette.textSecondary)
                        
                        Button("+0,1 kg") {
                            weight += 0.1
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Palette.textSecondary)
                    }
                }
                .matteCard(padding: 16)
                
                Spacer()
                
                // Botones Guardar y Cancelar
                VStack(spacing: 12) {
                    Button("Guardar") {
                        saveWeight()
                    }
                    .buttonStyle(.primaryButton)
                    
                    Button("Cancelar") {
                        isPresented = false
                    }
                    .buttonStyle(.secondaryButton)
                }
                .padding(.bottom, 20)
            }
            .padding(.horizontal, 20)
        }
        .presentationDetents([.fraction(0.80), .large])
        .presentationDragIndicator(.hidden)
    }
    
    private func saveWeight() {
        Task {
            _ = try? await services.weight.addEntry(weightKg: weight, date: Date(), note: nil)
            isPresented = false
        }
    }
}

#Preview {
    RegisterWeightSheet(isPresented: .constant(true))
}
