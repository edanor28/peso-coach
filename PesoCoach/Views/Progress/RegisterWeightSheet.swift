import SwiftUI

/// Pantalla 12 · Hoja Registrar peso (guia-diseño.md §4 Pantalla 12 y docs/design/12-registrar-peso.png).
struct RegisterWeightSheet: View {
    @Environment(\.services) private var services
    @Binding var isPresented: Bool
    
    @State private var weight: Double = 78.4
    @State private var initialWeight: Double = 78.4
    @State private var dragAccumulator: CGFloat = 0
    @State private var isShowingJumpAlert: Bool = false
    
    private let hapticFeedback = UIImpactFeedbackGenerator(style: .light)
    
    private var lastEntry: WeightEntry? {
        services.weight.entries.last
    }
    
    private var lastRecordedWeight: Double {
        lastEntry?.weightKg ?? services.weight.latestWeight
    }
    
    private var weightDelta: Double {
        weight - lastRecordedWeight
    }
    
    private var todayChipText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_ES")
        formatter.dateFormat = "d 'de' MMM"
        return "Hoy · \(formatter.string(from: Date()))"
    }
    
    private var deltaSubtitle: String {
        guard let entry = lastEntry else {
            return "Primer registro de peso"
        }
        let diff = weightDelta
        let dateForm = DateFormatter()
        dateForm.locale = Locale(identifier: "es_ES")
        dateForm.dateFormat = "d 'de' MMMM"
        let dateStr = dateForm.string(from: entry.date)
        
        if abs(diff) < 0.05 {
            return "Sin cambios desde el \(dateStr)"
        }
        let formattedDiff = String(format: "%.1f", abs(diff)).replacingOccurrences(of: ".", with: ",")
        if diff < 0 {
            return "−\(formattedDiff) kg desde el último registro (\(dateStr))"
        } else {
            return "+\(formattedDiff) kg desde el último registro (\(dateStr))"
        }
    }
    
    var body: some View {
        ZStack {
            // Fondo base opaco para evitar que se transparente la pantalla trasera (guia-diseño.md §3 y C3)
            Palette.ink
                .ignoresSafeArea()
            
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
                
                // Encabezado con fecha dinámica en español
                HStack {
                    SerifHeadline(text: "Registrar *peso*", size: 36)
                    Spacer()
                    Chip(text: todayChipText, style: .neutral)
                }
                .padding(.top, 4)
                
                // Cifra central grande y delta en tiempo real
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
                    
                    Text(deltaSubtitle)
                        .font(.captionText)
                        .foregroundStyle(abs(weightDelta) < 0.05 ? Palette.textSecondary : Palette.redText)
                }
                .padding(.vertical, 16)
                
                // Regla interactiva con arrastre fluido y háptico
                VStack(spacing: 12) {
                    ZStack(alignment: .center) {
                        // Marcas de la regla con desplazamiento visual
                        let offsetMod = CGFloat(Int(weight * 10) % 10) * -4.0
                        HStack(spacing: 8) {
                            ForEach(-12...12, id: \.self) { i in
                                Rectangle()
                                    .fill(i == 0 ? Palette.redHi : Color.white.opacity(i % 5 == 0 ? 0.40 : 0.15))
                                    .frame(width: i == 0 ? 3 : (i % 5 == 0 ? 2 : 1), height: i == 0 ? 46 : (i % 5 == 0 ? 32 : 18))
                            }
                        }
                        .offset(x: offsetMod)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        
                        // Selector central fijo
                        Circle()
                            .fill(Palette.redHi)
                            .frame(width: 8, height: 8)
                            .offset(y: -28)
                    }
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                let dragStep = value.translation.width - dragAccumulator
                                if abs(dragStep) >= 12 {
                                    let step = dragStep > 0 ? -0.1 : 0.1
                                    adjustWeight(by: step)
                                    dragAccumulator = value.translation.width
                                }
                            }
                            .onEnded { _ in
                                dragAccumulator = 0
                            }
                    )
                    
                    // Botones de microajuste rápido
                    HStack(spacing: 24) {
                        Button("−0,1 kg") {
                            adjustWeight(by: -0.1)
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Palette.textSecondary)
                        .buttonRepeatBehavior(.enabled)
                        
                        Button("+0,1 kg") {
                            adjustWeight(by: 0.1)
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Palette.textSecondary)
                        .buttonRepeatBehavior(.enabled)
                    }
                }
                .matteCard(padding: 16)
                
                Spacer()
                
                // Botones Guardar y Cancelar
                VStack(spacing: 12) {
                    Button("Guardar") {
                        handleSaveWeight()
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
        .presentationCornerRadius(34)
        .presentationBackground {
            ZStack {
                Palette.ink.opacity(0.85)
                Rectangle().fill(.ultraThinMaterial)
            }
        }
        .onAppear {
            let current = services.weight.latestWeight
            weight = current
            initialWeight = current
            hapticFeedback.prepare()
        }
        .alert("¿Confirmar variación de peso?", isPresented: $isShowingJumpAlert) {
            Button("Guardar de todos modos") {
                commitSaveWeight()
            }
            Button("Revisar", role: .cancel) {}
        } message: {
            let diffFormatted = String(format: "%.1f", abs(weightDelta)).replacingOccurrences(of: ".", with: ",")
            Text("Has seleccionado una variación de \(diffFormatted) kg respecto a tu último dato registrado. ¿Deseas confirmarlo?")
        }
    }
    
    private func adjustWeight(by delta: Double) {
        let newWeight = max(30.0, min(250.0, (weight + delta * 10).rounded() / 10))
        if newWeight != weight {
            weight = newWeight
            hapticFeedback.impactOccurred()
        }
    }
    
    private func handleSaveWeight() {
        if abs(weightDelta) > 5.0 && lastEntry != nil {
            isShowingJumpAlert = true
        } else {
            commitSaveWeight()
        }
    }
    
    private func commitSaveWeight() {
        Task {
            _ = try? await services.weight.addEntry(weightKg: weight, date: Date(), note: nil)
            if var user = services.auth.currentUser {
                user.currentWeight = weight
                services.auth.currentUser = user
            }
            isPresented = false
        }
    }
}

#Preview {
    RegisterWeightSheet(isPresented: .constant(true))
}
