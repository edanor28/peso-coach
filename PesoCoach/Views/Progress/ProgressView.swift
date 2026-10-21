import SwiftUI

/// Pantalla 4 · Progreso (guia-diseño.md §4 Pantalla 4 y docs/design/0-progreso.png).
struct ProgressView: View {
    @Environment(\.services) private var services
    
    @State private var selectedRange: WeightRange = .oneMonth
    @State private var isShowingRegisterSheet: Bool = false
    @State private var isTrendlineActive: Bool = true
    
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
    
    private var currentWeightValue: Double? {
        entries.last?.weightKg ?? services.auth.currentUser?.currentWeight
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
                HStack(alignment: .bottom, spacing: 12) {
                    if let currentWeight = currentWeightValue {
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text(String(format: "%.1f", currentWeight).replacingOccurrences(of: ".", with: ","))
                                .font(.weightHero)
                                .foregroundStyle(Palette.paper)
                                .tracking(-3.5)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                            
                            Text("kg")
                                .font(.statNumber(size: 28))
                                .foregroundStyle(Palette.textSecondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                        }
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    } else {
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text("—")
                                .font(.weightHero)
                                .foregroundStyle(Palette.textSecondary)
                                .tracking(-3.5)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                        }
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    }
                    
                    Chip(
                        text: variationChipText,
                        icon: variationIcon,
                        style: variationChipStyle
                    )
                    .padding(.bottom, 14)
                    
                    Spacer()
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                
                if services.weight.lastWriteWasPending {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 11, weight: .semibold))
                        Text("Guardado en el dispositivo. Se sincronizará cuando haya conexión.")
                            .font(.captionText)
                    }
                    .foregroundStyle(Palette.textSecondary)
                }
                
                // Tarjeta de cristal con gráfica y selector de rango
                VStack(alignment: .leading, spacing: 14) {
                    ViewThatFits(in: .horizontal) {
                        // Disposición en una sola línea para pantallas estándar y amplias
                        HStack(alignment: .center, spacing: 8) {
                            Text("EVOLUCIÓN")
                                .font(.labelTag)
                                .tracking(0.8)
                                .foregroundStyle(Palette.textSecondary)
                                .lineLimit(1)
                            
                            Spacer(minLength: 4)
                            
                            if entries.count >= 2 {
                                HStack(spacing: 6) {
                                    if entries.count >= 3 {
                                        trendlineButton
                                    }
                                    RangeSegmented(selectedRange: $selectedRange)
                                }
                            }
                        }
                        
                        // Disposición adaptativa en dos líneas para pantallas estrechas o texto grande
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("EVOLUCIÓN")
                                    .font(.labelTag)
                                    .tracking(0.8)
                                    .foregroundStyle(Palette.textSecondary)
                                Spacer()
                            }
                            
                            if entries.count >= 2 {
                                HStack(spacing: 6) {
                                    Spacer()
                                    if entries.count >= 3 {
                                        trendlineButton
                                    }
                                    RangeSegmented(selectedRange: $selectedRange)
                                }
                            }
                        }
                    }
                    
                    if entries.isEmpty {
                        VStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(Palette.burgundy.opacity(0.35))
                                    .frame(width: 54, height: 54)
                                    .overlay {
                                        Circle()
                                            .strokeBorder(Palette.red.opacity(0.35), lineWidth: 1.5)
                                    }
                                
                                Image(systemName: "chart.xyaxis.line")
                                    .font(.system(size: 24, weight: .semibold))
                                    .foregroundStyle(Palette.blush)
                            }
                            .padding(.top, 6)
                            
                            VStack(spacing: 6) {
                                Text("Comienza tu registro")
                                    .font(.system(size: 17, weight: .bold))
                                    .foregroundStyle(Palette.paper)
                                
                                Text("Registra tu peso para ver la evolución y tendencia de tu progreso.")
                                    .font(.bodyText)
                                    .foregroundStyle(Palette.textSecondary)
                                    .multilineTextAlignment(.center)
                                    .lineSpacing(3)
                                    .padding(.horizontal, 10)
                            }
                            
                            Button {
                                isShowingRegisterSheet = true
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "plus")
                                        .font(.system(size: 13, weight: .bold))
                                    Text("Registrar primer peso")
                                        .font(.system(size: 14, weight: .semibold))
                                }
                                .foregroundStyle(Palette.paper)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(Palette.burgundy.opacity(0.55), in: Capsule())
                                .overlay {
                                    Capsule()
                                        .strokeBorder(Palette.red.opacity(0.4), lineWidth: 1)
                                }
                            }
                            .buttonStyle(.plain)
                            .padding(.bottom, 6)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                    } else {
                        WeightChart(
                            entries: filteredEntries,
                            targetWeight: targetWeight,
                            dateRange: entries.count >= 2 ? currentRangeDomain : nil,
                            showTrendline: entries.count >= 3 && isTrendlineActive
                        )
                        .id(selectedRange)
                        
                        if entries.count == 1 {
                            Text("Registra otro día para ver tu tendencia.")
                                .font(.captionText)
                                .foregroundStyle(Palette.textSecondary)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.top, 4)
                        }
                    }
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
                    
                    if entries.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "scalemass")
                                .font(.system(size: 26))
                                .foregroundStyle(Palette.textSecondary)
                                .padding(.top, 4)
                            
                            Text("No hay registros todavía")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(Palette.paper)
                            
                            Text("Tus mediciones diarias aparecerán aquí conforme las anotes.")
                                .font(.captionText)
                                .foregroundStyle(Palette.textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.bottom, 4)
                        }
                        .frame(maxWidth: .infinity)
                        .matteCard(cornerRadius: 22, padding: 20)
                    } else {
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
                }
                
                // Espaciador inferior mínimo para scroll limpio
                Spacer().frame(height: 20)
            }
            .padding(.horizontal, 20)
        }
        .topFade()
        .sheet(isPresented: $isShowingRegisterSheet) {
            RegisterWeightSheet(isPresented: $isShowingRegisterSheet)
        }
        .onAppear {
            Task {
                do {
                    _ = try await services.weight.fetchEntries()
                } catch {
                    #if DEBUG
                    print("Error al cargar historial de peso: \(error.localizedDescription)")
                    #endif
                }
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
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                
                Text(diffWithNext(index: index))
                    .font(.captionText)
                    .foregroundStyle(Palette.redText)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 8)
    }
    
    private func diffWithNext(index: Int) -> String {
        let reversedList = Array(entries.reversed())
        guard index + 1 < reversedList.count else {
            return reversedList.count == 1 ? "Primer registro" : "—"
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
    
    private var trendlineButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.18)) {
                isTrendlineActive.toggle()
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 11, weight: .semibold))
                
                Text("Tendencia")
                    .font(.system(size: 12, weight: isTrendlineActive ? .semibold : .medium))
            }
            .foregroundStyle(isTrendlineActive ? Palette.blush : Palette.textSecondary)
            .padding(.vertical, 5)
            .padding(.horizontal, 9)
            .background {
                if isTrendlineActive {
                    Capsule(style: .continuous)
                        .fill(Palette.burgundy.opacity(0.35))
                        .overlay {
                            Capsule(style: .continuous)
                                .strokeBorder(Palette.blush.opacity(0.45), lineWidth: 1)
                        }
                } else {
                    Capsule(style: .continuous)
                        .fill(Color.white.opacity(0.05))
                        .overlay {
                            Capsule(style: .continuous)
                                .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                        }
                }
            }
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: isTrendlineActive)
        .accessibilityLabel(isTrendlineActive ? "Ocultar línea de tendencia" : "Mostrar línea de tendencia")
        .accessibilityHint("Alterna la línea discontinua de tendencia en la gráfica de evolución")
    }
}

#Preview {
    ZStack {
        AmbientBackground()
        ProgressView()
    }
}
