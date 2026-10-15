import SwiftUI

/// Pantalla 4 · Progreso (guia-diseño.md §4 Pantalla 4 y docs/design/0-progreso.png).
struct ProgressView: View {
    @Environment(\.services) private var services
    
    @State private var selectedRange: WeightRange = .oneMonth
    @State private var isShowingRegisterSheet: Bool = false
    
    private var entries: [WeightEntry] {
        services.weight.entries
    }
    
    private var filteredEntries: [WeightEntry] {
        let calendar = Calendar.current
        let now = Date()
        let cutoff: Date?
        switch selectedRange {
        case .oneWeek:
            cutoff = calendar.date(byAdding: .day, value: -7, to: now)
        case .oneMonth:
            cutoff = calendar.date(byAdding: .month, value: -1, to: now)
        case .threeMonths:
            cutoff = calendar.date(byAdding: .month, value: -3, to: now)
        case .sixMonths:
            cutoff = calendar.date(byAdding: .month, value: -6, to: now)
        case .all:
            cutoff = nil
        }
        guard let cutoff = cutoff else { return entries }
        let result = entries.filter { $0.date >= cutoff }
        return result.isEmpty ? entries : result
    }
    
    private var latestWeight: Double {
        services.weight.latestWeight
    }
    
    private var targetWeight: Double {
        services.auth.currentUser?.targetWeight ?? 73.0
    }
    
    private var variationDiff: Double? {
        let list = filteredEntries
        guard let first = list.first, let last = list.last, list.count > 1 else {
            return nil
        }
        return last.weightKg - first.weightKg
    }
    
    private var variationChipText: String {
        guard let diff = variationDiff, abs(diff) >= 0.05 else {
            return "Sin cambios"
        }
        let formatted = String(format: "%.1f", abs(diff)).replacingOccurrences(of: ".", with: ",")
        if diff < 0 {
            return "↓ −\(formatted) kg"
        } else {
            return "↑ +\(formatted) kg"
        }
    }
    
    private var variationChipStyle: ChipStyle {
        guard let diff = variationDiff, abs(diff) >= 0.05 else {
            return .neutral
        }
        return .redTint
    }
    
    private var variationIcon: String? {
        guard let diff = variationDiff, abs(diff) >= 0.05 else {
            return nil
        }
        return diff < 0 ? "arrow.down" : "arrow.up"
    }
    
    private var currentRangeDomain: ClosedRange<Date>? {
        let now = Date()
        let calendar = Calendar.current
        switch selectedRange {
        case .oneWeek:
            let start = calendar.date(byAdding: .day, value: -7, to: now) ?? now
            return start...now
        case .oneMonth:
            let start = calendar.date(byAdding: .month, value: -1, to: now) ?? now
            return start...now
        case .threeMonths:
            let start = calendar.date(byAdding: .month, value: -3, to: now) ?? now
            return start...now
        case .sixMonths:
            let start = calendar.date(byAdding: .month, value: -6, to: now) ?? now
            return start...now
        case .all:
            if let first = entries.map(\.date).min() {
                return min(first, now)...now
            }
            return nil
        }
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
                        text: variationChipText,
                        icon: variationIcon,
                        style: variationChipStyle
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
                    
                    WeightChart(
                        entries: filteredEntries,
                        targetWeight: targetWeight,
                        dateRange: currentRangeDomain
                    )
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
                        Text("Meta \(String(format: "%.1f", targetWeight).replacingOccurrences(of: ".", with: ",")) kg")
                            .font(.captionText)
                            .foregroundStyle(Palette.redText)
                    }
                    
                    VStack(spacing: 0) {
                        ForEach(Array(entries.reversed().prefix(5).enumerated()), id: \.element.id) { index, entry in
                            weightHistoryRow(entry, index: index)
                            
                            if index < min(entries.count, 5) - 1 {
                                MatteDivider()
                            }
                        }
                    }
                    .matteCard(cornerRadius: 22, padding: 14)
                }
                
                // Espaciador inferior mínimo para scroll limpio
                Spacer().frame(height: 20)
            }
            .padding(.horizontal, 20)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            Color.clear
                .frame(height: 8)
                .background {
                    Rectangle()
                        .fill(.ultraThinMaterial)
                        .overlay {
                            LinearGradient(
                                colors: [
                                    Palette.ink.opacity(0.95),
                                    Palette.ink.opacity(0.50),
                                    Palette.ink.opacity(0.0)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        }
                        .ignoresSafeArea(edges: .top)
                }
        }
        .sheet(isPresented: $isShowingRegisterSheet) {
            RegisterWeightSheet(isPresented: $isShowingRegisterSheet)
        }
        .onAppear {
            Task {
                _ = try? await services.weight.fetchEntries()
            }
        }
    }
    
    private func weightHistoryRow(_ entry: WeightEntry, index: Int) -> some View {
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
                
                Text(diffWithNext(index: index))
                    .font(.captionText)
                    .foregroundStyle(Palette.redText)
            }
        }
        .padding(.vertical, 8)
    }
    
    private func diffWithNext(index: Int) -> String {
        let reversedList = Array(entries.reversed())
        guard index + 1 < reversedList.count else {
            return "—"
        }
        let current = reversedList[index].weightKg
        let previous = reversedList[index + 1].weightKg
        let diff = current - previous
        let prefix = diff <= 0 ? "−" : "+"
        return "\(prefix)\(String(format: "%.1f", abs(diff)).replacingOccurrences(of: ".", with: ",")) kg"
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
