import SwiftUI
import Charts

/// Punto de la línea de tendencia para cálculo y representación en Swift Charts.
private struct TrendPoint: Identifiable {
    let id: String
    let date: Date
    let value: Double
}

/// Gráfica de evolución de peso corporal mediante Swift Charts (guia-diseño.md §4 Pantalla 4).
/// - LineMark en `paper` (2.4 pt)
/// - AreaMark degradado `redHi` 42% -> 0%
/// - Línea de tendencia discontinua en `blush` 80% (1.8 pt, dash [5, 4])
/// - PointMark en el último dato con halo y borde rojo
/// - Eje Y ajustado al rango de los datos y la meta
struct WeightChart: View {
    let entries: [WeightEntry]
    var targetWeight: Double = 73.0
    var dateRange: ClosedRange<Date>? = nil
    var showTrendline: Bool = true
    
    private var sortedEntries: [WeightEntry] {
        entries.sorted { $0.date < $1.date }
    }
    
    /// Línea de tendencia calculada mediante Suavizado Exponencial Ponderado (EMA con atenuación temporal).
    /// Filtra las fluctuaciones agudas debidas a retención de líquidos y recargas de glucógeno.
    private var trendlinePoints: [TrendPoint] {
        guard showTrendline, sortedEntries.count >= 3 else { return [] }
        
        var points: [TrendPoint] = []
        var currentEMA = sortedEntries[0].weightKg
        points.append(TrendPoint(id: "\(sortedEntries[0].id)-trend", date: sortedEntries[0].date, value: currentEMA))
        
        let baseAlpha = 0.25
        for i in 1..<sortedEntries.count {
            let entry = sortedEntries[i]
            let prevEntry = sortedEntries[i - 1]
            let seconds = entry.date.timeIntervalSince(prevEntry.date)
            let days = max(1.0, seconds / 86400.0)
            let effectiveAlpha = min(1.0, max(0.05, 1.0 - pow(1.0 - baseAlpha, days)))
            currentEMA = currentEMA + effectiveAlpha * (entry.weightKg - currentEMA)
            points.append(TrendPoint(id: "\(entry.id)-trend", date: entry.date, value: currentEMA))
        }
        return points
    }
    
    private var minY: Double {
        let values = entries.map(\.weightKg) + [targetWeight]
        let minWeight = values.min() ?? 70.0
        return floor(minWeight - 1.5)
    }
    
    private var maxY: Double {
        let values = entries.map(\.weightKg) + [targetWeight]
        let maxWeight = values.max() ?? 82.0
        return ceil(maxWeight + 1.0)
    }
    
    private var distinctDates: [Date] {
        let calendar = Calendar.current
        var seen = Set<String>()
        var result: [Date] = []
        for entry in sortedEntries {
            let comps = calendar.dateComponents([.year, .month, .day], from: entry.date)
            let key = "\(comps.year ?? 0)-\(comps.month ?? 0)-\(comps.day ?? 0)"
            if !seen.contains(key) {
                seen.insert(key)
                result.append(calendar.startOfDay(for: entry.date))
            }
        }
        return result
    }
    
    private var xAxisValues: [Date] {
        let dates = distinctDates
        if dates.count <= 4 {
            return dates
        }
        // Tomar hasta 4 puntos equidistantes incluyendo el primero y el último
        let step = Double(dates.count - 1) / 3.0
        return [
            dates[0],
            dates[Int((1.0 * step).rounded())],
            dates[Int((2.0 * step).rounded())],
            dates[dates.count - 1]
        ]
    }
    
    private var chartAccessibilityLabel: String {
        let lastWeight = sortedEntries.last?.weightKg ?? targetWeight
        let weightString = String(format: "%.1f", lastWeight).replacingOccurrences(of: ".", with: ",")
        var label = "Gráfica de evolución de peso. Último peso registrado: \(weightString) kilos"
        
        if showTrendline, let currentTrend = trendlinePoints.last?.value {
            let trendString = String(format: "%.1f", currentTrend).replacingOccurrences(of: ".", with: ",")
            label += ". Tendencia actual: \(trendString) kilos"
        }
        
        return label
    }
    
    var body: some View {
        Group {
            if let dateRange {
                chartContent
                    .chartXScale(domain: dateRange)
            } else {
                chartContent
            }
        }
        .chartPlotStyle { plotArea in
            // BUG-23: Margen derecho al área de trazado para evitar que los puntos toquen el eje Y
            plotArea.padding(.trailing, 42)
        }
        .chartYScale(domain: minY...maxY)
        .chartXAxis {
            AxisMarks(values: xAxisValues) { value in
                AxisValueLabel {
                    if let date = value.as(Date.self) {
                        Text(formatAxisDate(date))
                            .font(.captionText)
                            .foregroundStyle(Palette.textSecondary)
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .trailing, values: .automatic(desiredCount: 4)) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 1))
                    .foregroundStyle(Color.white.opacity(0.07))
                AxisValueLabel {
                    if let val = value.as(Double.self) {
                        Text(String(format: "%.0f kg", val))
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Palette.textSecondary)
                    }
                }
            }
        }
        .frame(height: 190)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(chartAccessibilityLabel)
    }
    
    private func formatAxisDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_ES")
        formatter.dateFormat = "d MMM"
        return formatter.string(from: date).lowercased()
    }
    
    @ViewBuilder
    private var chartContent: some View {
        Chart {
            // Línea meta de referencia discontinua
            RuleMark(y: .value("Meta", targetWeight))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                .foregroundStyle(Palette.redText.opacity(0.35))
            
            // Área degradada bajo la curva (solo si hay al menos 2 registros)
            if sortedEntries.count >= 2 {
                ForEach(sortedEntries) { entry in
                    AreaMark(
                        x: .value("Fecha", entry.date, unit: .day),
                        y: .value("Peso", entry.weightKg)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Palette.redHi.opacity(0.42), Palette.redHi.opacity(0.0)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
            }
            
            // Línea de tendencia de peso (Media móvil / EMA)
            if showTrendline && trendlinePoints.count >= 3 {
                ForEach(trendlinePoints) { point in
                    LineMark(
                        x: .value("Fecha", point.date, unit: .day),
                        y: .value("Tendencia", point.value)
                    )
                    .interpolationMethod(.catmullRom)
                    .lineStyle(StrokeStyle(lineWidth: 1.8, dash: [5, 4]))
                    .foregroundStyle(Palette.blush.opacity(0.80))
                }
            }
            
            // Línea de peso (solo si hay al menos 2 registros)
            if sortedEntries.count >= 2 {
                ForEach(sortedEntries) { entry in
                    LineMark(
                        x: .value("Fecha", entry.date, unit: .day),
                        y: .value("Peso", entry.weightKg)
                    )
                    .interpolationMethod(.catmullRom)
                    .lineStyle(StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
                    .foregroundStyle(Palette.paper)
                }
            }
            
            // Punto activo solo en el último registro
            if let last = sortedEntries.last {
                PointMark(
                    x: .value("Fecha", last.date, unit: .day),
                    y: .value("Peso", last.weightKg)
                )
                .symbol {
                    ZStack {
                        Circle()
                            .fill(Palette.redHi.opacity(0.30))
                            .frame(width: 18, height: 18)
                        Circle()
                            .fill(Palette.paper)
                            .frame(width: 8, height: 8)
                            .overlay {
                                Circle()
                                    .strokeBorder(Palette.redHi, lineWidth: 2)
                            }
                    }
                }
            }
        }
    }
}

#Preview {
    ZStack {
        AmbientBackground()
        WeightChart(entries: WeightEntry.mockEntries, showTrendline: true)
            .glassCard()
            .padding()
    }
}
