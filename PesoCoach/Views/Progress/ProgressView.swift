import SwiftUI

/// Pantalla 4 · Progreso (guia-diseño.md §4 Pantalla 4 y docs/design/0-progreso.png).
struct ProgressView: View {
    @Environment(\.services) private var services
    
    @State private var selectedRange: WeightRange = .oneMonth
    @State private var isShowingRegisterSheet: Bool = false
    
    private var entries: [WeightEntry] {
        services.weight.entries
    }
    
    private var latestWeight: Double {
        services.weight.latestWeight
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                // Titular de pantalla
                SerifHeadline(text: "Tu *peso*")
                    .padding(.top, 16)
                
                // Cifra protagonista y chip de variación
                HStack(alignment: .bottom, spacing: 14) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(String(format: "%.1f", latestWeight).replacingOccurrences(of: ".", with: ","))
                            .font(.weightHero)
                            .foregroundStyle(Palette.paper)
                            .tracking(-3.5)
                        
                        Text("kg")
                            .font(.statNumber(size: 28))
                            .foregroundStyle(Palette.textSecondary)
                    }
                    
                    Chip(
                        text: "↓ 2,1 kg este mes",
                        icon: "arrow.down",
                        style: .redTint
                    )
                    .padding(.bottom, 14)
                    
                    Spacer()
                }
                
                // Tarjeta de cristal con gráfica y selector de rango
                VStack(alignment: .trailing, spacing: 14) {
                    HStack {
                        Text("EVOLUCIÓN")
                            .font(.labelTag)
                            .tracking(0.8)
                            .foregroundStyle(Palette.textSecondary)
                        Spacer()
                        RangeSegmented(selectedRange: $selectedRange)
                    }
                    
                    WeightChart(entries: entries, targetWeight: 73.0)
                }
                .glassCard(cornerRadius: 28, padding: 20)
                
                // Botón Registrar peso
                Button {
                    isShowingRegisterSheet = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "plus")
                            .font(.system(size: 15, weight: .bold))
                        Text("Registrar peso de hoy")
                    }
                }
                .buttonStyle(.primaryButton)
                
                // Sección de últimos registros
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("ÚLTIMOS REGISTROS")
                            .font(.labelTag)
                            .tracking(0.8)
                            .foregroundStyle(Palette.textSecondary)
                        Spacer()
                        Text("Meta 73,0 kg")
                            .font(.captionText)
                            .foregroundStyle(Palette.redText)
                    }
                    
                    VStack(spacing: 0) {
                        ForEach(Array(entries.reversed().prefix(5).enumerated()), id: \.element.id) { index, entry in
                            weightHistoryRow(entry)
                            
                            if index < min(entries.count, 5) - 1 {
                                MatteDivider()
                            }
                        }
                    }
                    .matteCard(cornerRadius: 22, padding: 14)
                }
                
                // Espacio para la tab bar flotante
                Spacer().frame(height: 90)
            }
            .padding(.horizontal, 20)
        }
        .sheet(isPresented: $isShowingRegisterSheet) {
            RegisterWeightSheet(isPresented: $isShowingRegisterSheet)
        }
    }
    
    private func weightHistoryRow(_ entry: WeightEntry) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(formatDate(entry.date))
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Palette.paper)
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Text(String(format: "%.1f kg", entry.weightKg).replacingOccurrences(of: ".", with: ","))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Palette.paper)
                
                Text("−0,3 kg")
                    .font(.captionText)
                    .foregroundStyle(Palette.redText)
            }
        }
        .padding(.vertical, 8)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_ES")
        formatter.dateFormat = "d 'de' MMMM"
        return formatter.string(from: date)
    }
}

#Preview {
    ZStack {
        AmbientBackground()
        ProgressView()
    }
}
