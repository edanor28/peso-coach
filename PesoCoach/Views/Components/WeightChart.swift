import SwiftUI
import Charts

/// Gráfica de evolución de peso corporal mediante Swift Charts (guia-diseño.md §4 Pantalla 4).
/// - LineMark en `paper` (2.4 pt)
/// - AreaMark degradado `redHi` 42% -> 0%
/// - PointMark en el último dato con halo y borde rojo
/// - Eje Y ajustado al rango de los datos y la meta
struct WeightChart: View {
    let entries: [WeightEntry]
    var targetWeight: Double = 73.0
    var dateRange: ClosedRange<Date>? = nil
    
    private var sortedEntries: [WeightEntry] {
        entries.sorted { $0.date < $1.date }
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
        .accessibilityLabel("Gráfica de evolución de peso. Último peso registrado: \(String(format: "%.1f", sortedEntries.last?.weightKg ?? targetWeight).replacingOccurrences(of: ".", with: ",")) kilos")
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
            
            // Área degradada bajo la curva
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
            
            // Línea de peso
            ForEach(sortedEntries) { entry in
                LineMark(
                    x: .value("Fecha", entry.date, unit: .day),
                    y: .value("Peso", entry.weightKg)
                )
                .interpolationMethod(.catmullRom)
                .lineStyle(StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
                .foregroundStyle(Palette.paper)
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
        WeightChart(entries: WeightEntry.mockEntries)
            .glassCard()
            .padding()
    }
}
