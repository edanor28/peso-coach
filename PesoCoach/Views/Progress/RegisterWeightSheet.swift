import SwiftUI

/// Pantalla 12 · Hoja Registrar peso (guia-diseño.md §4 Pantalla 12 y BUG-20).
/// Selector híbrido de 3 vías:
/// 1. Regla deslizante horizontal continua con háptico suave cada 0,1 kg.
/// 2. Entrada directa por teclado numérico decimal al tocar la cifra grande.
/// 3. Botones de microajuste (-0,1 kg / +0,1 kg) con área táctil accesible de 44 pt y repeat.
struct RegisterWeightSheet: View {
    @Environment(\.services) private var services
    @Binding var isPresented: Bool
    
    @State private var weight: Double = 75.0
    @State private var initialWeight: Double = 75.0
    @State private var dragStartWeight: Double = 75.0
    @State private var isDragging: Bool = false
    @State private var isShowingDirectInput: Bool = false
    @State private var isShowingJumpAlert: Bool = false
    @State private var currentAppError: AppError? = nil
    @State private var isShowingErrorAlert: Bool = false
    @State private var isSaving: Bool = false
    
    private let hapticFeedback = UIImpactFeedbackGenerator(style: .light)
    private let stepWidth: CGFloat = 8.5
    
    private var lastEntry: WeightEntry? {
        services.weight.entries.last
    }
    
    private var lastRecordedWeight: Double? {
        lastEntry?.weightKg ?? services.auth.currentUser?.currentWeight ?? (services.weight.latestWeight > 0 ? services.weight.latestWeight : nil)
    }

    private var weightDelta: Double {
        guard let base = lastRecordedWeight else { return 0.0 }
        return weight - base
    }

    private var todayChipText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_ES")
        formatter.dateFormat = "d 'de' MMM"
        return "Hoy · \(formatter.string(from: Date()))"
    }
    
    private var deltaSubtitle: String {
        let calendar = Calendar.current
        if let todayEntry = services.weight.entries.first(where: { calendar.isDateInToday($0.date) }) {
            let todayFormatted = String(format: "%.1f", todayEntry.weightKg).replacingOccurrences(of: ".", with: ",")
            return "Sustituirá tu registro de hoy (\(todayFormatted) kg)"
        }
        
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
            // Fondo base opaco para evitar que se transparente la pantalla trasera
            Palette.ink
                .ignoresSafeArea()
            
            AmbientBackground(
                topSpotOffset: CGSize(width: -80, height: -180),
                bottomSpotOffset: CGSize(width: 80, height: 180)
            )
            
            VStack(spacing: 20) {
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
                
                // Cifra central grande interactiva (Vía 2: Tocar para editar con teclado)
                VStack(spacing: 6) {
                    Button {
                        isShowingDirectInput = true
                    } label: {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text(String(format: "%.1f", weight).replacingOccurrences(of: ".", with: ","))
                                .font(.system(size: 84, weight: .bold, design: .default))
                                .foregroundStyle(Palette.paper)
                                .tracking(-4)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                            
                            Text("kg")
                                .font(.statNumber(size: 32))
                                .foregroundStyle(Palette.textSecondary)
                            
                            Image(systemName: "pencil")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(Palette.blush)
                                .offset(y: -24)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    
                    Text(deltaSubtitle)
                        .font(.captionText)
                        .foregroundStyle(abs(weightDelta) < 0.05 ? Palette.textSecondary : Palette.redText)
                }
                .padding(.vertical, 8)
                
                // Regla interactiva continua y botones de ajuste (Vía 1 y Vía 3)
                VStack(spacing: 16) {
                    // Contenedor de la regla deslizante con indicador central fijo
                    ZStack(alignment: .center) {
                        // Marcas de la regla calculadas en ventana alrededor del peso actual
                        rulerMarksView
                            .frame(height: 70)
                            .clipped()
                            .contentShape(Rectangle())
                            .gesture(
                                DragGesture(minimumDistance: 1)
                                    .onChanged { value in
                                        if !isDragging {
                                            isDragging = true
                                            dragStartWeight = weight
                                        }
                                        let deltaKg = -Double(value.translation.width / stepWidth) * 0.1
                                        let rawNew = max(30.0, min(250.0, ((dragStartWeight + deltaKg) * 10.0).rounded() / 10.0))
                                        if rawNew != weight {
                                            weight = rawNew
                                            hapticFeedback.impactOccurred()
                                        }
                                    }
                                    .onEnded { _ in
                                        isDragging = false
                                        dragStartWeight = weight
                                    }
                            )
                        
                        // Indicador central fijo rojo
                        VStack(spacing: 2) {
                            Circle()
                                .fill(Palette.redHi)
                                .frame(width: 8, height: 8)
                            
                            Rectangle()
                                .fill(Palette.redHi)
                                .frame(width: 3, height: 46)
                        }
                        .allowsHitTesting(false)
                    }
                    
                    // Vía 3: Botones de microajuste rápido (-0,1 kg y +0,1 kg) con área táctil 44pt
                    HStack(spacing: 24) {
                        Button {
                            adjustWeight(by: -0.1)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "minus")
                                    .font(.system(size: 13, weight: .bold))
                                Text("0,1 kg")
                                    .font(.system(size: 15, weight: .semibold))
                            }
                            .foregroundStyle(Palette.paper)
                            .frame(minWidth: 100, minHeight: 44)
                            .background(Capsule().fill(Color.white.opacity(0.08)))
                            .overlay(Capsule().strokeBorder(Color.white.opacity(0.14), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .buttonRepeatBehavior(.enabled)
                        
                        Button {
                            adjustWeight(by: 0.1)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "plus")
                                    .font(.system(size: 13, weight: .bold))
                                Text("0,1 kg")
                                    .font(.system(size: 15, weight: .semibold))
                            }
                            .foregroundStyle(Palette.paper)
                            .frame(minWidth: 100, minHeight: 44)
                            .background(Capsule().fill(Color.white.opacity(0.08)))
                            .overlay(Capsule().strokeBorder(Color.white.opacity(0.14), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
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
        .presentationDetents([.fraction(0.85), .large])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(34)
        .presentationBackground {
            ZStack {
                Palette.ink.opacity(0.85)
                Rectangle().fill(.ultraThinMaterial)
            }
        }
        .sheet(isPresented: $isShowingDirectInput) {
            DirectWeightInputSheet(
                initialWeight: weight,
                onSave: { newWeight in
                    weight = newWeight
                    dragStartWeight = newWeight
                },
                onDismiss: {
                    isShowingDirectInput = false
                }
            )
        }
        .onAppear {
            initializeWeight()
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
        .alert(
            "Error al registrar peso",
            isPresented: $isShowingErrorAlert,
            presenting: currentAppError
        ) { _ in
            Button("Aceptar", role: .cancel) {}
        } message: { error in
            Text(error.localizedDescription)
        }
    }
    
    private var rulerMarksView: some View {
        GeometryReader { proxy in
            let centerX = proxy.size.width / 2.0
            let baseKg = Int(floor(weight))
            let fraction = weight - Double(baseKg)
            let fineOffset = -CGFloat(fraction * 10) * stepWidth
            
            HStack(spacing: 0) {
                ForEach(-35...35, id: \.self) { offsetFromBase in
                    let tickVal = Double(baseKg) + Double(offsetFromBase) * 0.1
                    let isWithinRange = tickVal >= 30.0 && tickVal <= 250.0
                    let isMajor = (offsetFromBase % 10 == 0)
                    let isMedium = (offsetFromBase % 5 == 0)
                    
                    VStack(spacing: 4) {
                        Rectangle()
                            .fill(isWithinRange ? Color.white.opacity(isMajor ? 0.60 : (isMedium ? 0.35 : 0.18)) : Color.clear)
                            .frame(width: isMajor ? 2.5 : (isMedium ? 1.5 : 1.0), height: isMajor ? 36 : (isMedium ? 24 : 15))
                        
                        if isMajor && isWithinRange {
                            Text("\(Int(tickVal.rounded()))")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(Palette.textSecondary)
                                .lineLimit(1)
                                .fixedSize(horizontal: true, vertical: false)
                        } else {
                            Text("")
                                .font(.system(size: 11))
                        }
                    }
                    .frame(width: stepWidth)
                }
            }
            .offset(x: centerX - 35.5 * stepWidth + fineOffset)
        }
    }
    
    private func initializeWeight() {
        let current = lastRecordedWeight ?? 75.0
        let clamped = max(30.0, min(250.0, ((current * 10.0).rounded() / 10.0)))
        self.weight = clamped
        self.initialWeight = clamped
        self.dragStartWeight = clamped
        self.hapticFeedback.prepare()
    }

    private func adjustWeight(by delta: Double) {
        let newWeight = max(30.0, min(250.0, ((weight + delta) * 10.0).rounded() / 10.0))
        if newWeight != weight {
            weight = newWeight
            dragStartWeight = newWeight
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
        guard !isSaving else { return }
        isSaving = true
        Task {
            do {
                _ = try await services.weight.addEntry(weightKg: weight, date: Date(), note: nil)
                if var user = services.auth.currentUser {
                    user.currentWeight = weight
                    services.auth.currentUser = user
                }
                isPresented = false
            } catch {
                let appError = AppError.from(error)
                self.currentAppError = appError
                self.isShowingErrorAlert = true
            }
            isSaving = false
        }
    }
}

/// Hoja modal de edición directa de peso por teclado numérico decimal (BUG-20 Vía 2).
private struct DirectWeightInputSheet: View {
    let initialWeight: Double
    var onSave: (Double) -> Void
    var onDismiss: () -> Void
    
    @State private var text: String = ""
    @FocusState private var isFieldFocused: Bool
    
    var body: some View {
        ZStack {
            Palette.ink.ignoresSafeArea()
            
            VStack(spacing: 24) {
                Capsule()
                    .fill(Color.white.opacity(0.20))
                    .frame(width: 38, height: 5)
                    .padding(.top, 14)
                
                HStack {
                    Text("EDITAR PESO")
                        .font(.labelTag)
                        .tracking(0.8)
                        .foregroundStyle(Palette.textSecondary)
                    Spacer()
                    Button("Cancelar") {
                        onDismiss()
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Palette.blush)
                }
                .padding(.horizontal, 20)
                
                VStack(spacing: 8) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        TextField("75,0", text: $text)
                            .keyboardType(.decimalPad)
                            .focused($isFieldFocused)
                            .font(.system(size: 56, weight: .bold))
                            .foregroundStyle(Palette.paper)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 220)
                        
                        Text("kg")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(Palette.textSecondary)
                    }
                    
                    Text("Escribe directamente tu peso con teclado decimal.")
                        .font(.captionText)
                        .foregroundStyle(Palette.textTertiary)
                }
                .padding(.vertical, 16)
                
                // Botones de acceso rápido
                HStack(spacing: 10) {
                    ForEach([65.0, 70.0, 75.0, 80.0, 85.0, 90.0, 100.0], id: \.self) { quickVal in
                        Button {
                            text = String(format: "%.1f", quickVal).replacingOccurrences(of: ".", with: ",")
                        } label: {
                            Text("\(Int(quickVal))")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(Palette.paper)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                                .background(Capsule().fill(Color.white.opacity(0.08)))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
                
                Button("Aplicar peso") {
                    applyInput()
                }
                .buttonStyle(.primaryButton)
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
        }
        .presentationDetents([.height(340)])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(28)
        .onAppear {
            text = String(format: "%.1f", initialWeight).replacingOccurrences(of: ".", with: ",")
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isFieldFocused = true
            }
        }
    }
    
    private func applyInput() {
        let clean = text.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespacesAndNewlines)
        if let val = Double(clean) {
            let clamped = max(30.0, min(250.0, (val * 10).rounded() / 10))
            onSave(clamped)
            onDismiss()
        } else {
            onDismiss()
        }
    }
}

#Preview {
    RegisterWeightSheet(isPresented: .constant(true))
}
