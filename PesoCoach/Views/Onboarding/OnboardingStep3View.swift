import SwiftUI

/// Pantalla 11 · Onboarding Paso 3 (guia-diseño.md §4 Pantalla 11 y docs/design/11-onboarding-03.png).
/// Arquitectura Motor IA · Prompt Maestro 2: Selector contextual de 3 entornos con revelación progresiva y modo silencioso.
struct OnboardingStep3View: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    @Binding var daysPerWeek: Int
    @Binding var experienceLevel: UserProfile.ExperienceLevel
    @Binding var selectedEnvironment: UserProfile.TrainingEnvironment
    @Binding var selectedEquipment: [String]
    @Binding var isSilentMode: Bool
    
    var isSaving: Bool = false
    var onCreatePlan: () -> Void
    var onBack: () -> Void
    
    private let homeEquipmentOptions = [
        "Mancuernas",
        "Bandas elásticas",
        "Barra",
        "Banco regulable",
        "Kettlebell"
    ]
    
    private var canCreatePlan: Bool {
        if isSaving { return false }
        if selectedEnvironment == .equipmentHome {
            return !selectedEquipment.isEmpty
        }
        return true
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                // Progreso
                ProgressSegments(totalSegments: 3, currentStep: 3)
                    .padding(.top, 16)
                
                Text("PASO 3 DE 3")
                    .font(.labelTag)
                    .tracking(1.0)
                    .foregroundStyle(Palette.textSecondary)
                
                // Titular
                VStack(alignment: .leading, spacing: 6) {
                    SerifHeadline(text: "¿Cómo *entrenas?*")
                    
                    Text("Adaptamos la rutina a tu espacio, tu equipo y tus vecinos.")
                        .font(.bodyText)
                        .foregroundStyle(Palette.textSecondary)
                }
                
                // 1. Días por semana
                VStack(alignment: .leading, spacing: 10) {
                    Text("DÍAS POR SEMANA")
                        .font(.labelTag)
                        .tracking(0.8)
                        .foregroundStyle(Palette.textSecondary)
                    
                    HStack(spacing: 8) {
                        ForEach(2...6, id: \.self) { days in
                            let isSelected = daysPerWeek == days
                            
                            Button {
                                daysPerWeek = days
                            } label: {
                                VStack(spacing: 2) {
                                    Text("\(days)")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundStyle(isSelected ? Palette.paper : Palette.textSecondary)
                                    Text("días")
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundStyle(isSelected ? Palette.redText : Palette.textTertiary)
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background {
                                    if isSelected {
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .fill(.ultraThinMaterial)
                                    } else {
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .fill(Palette.matte)
                                    }
                                }
                                .overlay {
                                    let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    if isSelected {
                                        shape.strokeBorder(Palette.red.opacity(0.95), lineWidth: 1.5)
                                    } else {
                                        shape.strokeBorder(Color.white.opacity(0.06), lineWidth: 1)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                
                // 2. Experiencia
                VStack(alignment: .leading, spacing: 10) {
                    Text("EXPERIENCIA")
                        .font(.labelTag)
                        .tracking(0.8)
                        .foregroundStyle(Palette.textSecondary)
                    
                    VStack(spacing: 1) {
                        ForEach(UserProfile.ExperienceLevel.allCases, id: \.self) { level in
                            let isSelected = experienceLevel == level
                            
                            Button {
                                experienceLevel = level
                            } label: {
                                HStack(spacing: 12) {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(level.rawValue)
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundStyle(Palette.paper)
                                        Text(level.subtitle)
                                            .font(.captionText)
                                            .foregroundStyle(Palette.textSecondary)
                                    }
                                    
                                    Spacer()
                                    
                                    ZStack {
                                        Circle()
                                            .strokeBorder(isSelected ? Palette.redHi : Color.white.opacity(0.20), lineWidth: 1.5)
                                            .frame(width: 20, height: 20)
                                        
                                        if isSelected {
                                            Circle()
                                                .fill(Palette.redHi)
                                                .frame(width: 10, height: 10)
                                        }
                                    }
                                }
                                .padding(.vertical, 14)
                                .padding(.horizontal, 16)
                            }
                            .buttonStyle(.plain)
                            
                            if level != UserProfile.ExperienceLevel.allCases.last {
                                MatteDivider()
                            }
                        }
                    }
                    .matteCard(padding: 0)
                }
                
                // 3. Entorno de entrenamiento (Macro-tarjetas Ley de Hick)
                VStack(alignment: .leading, spacing: 10) {
                    Text("TU ENTORNO")
                        .font(.labelTag)
                        .tracking(0.8)
                        .foregroundStyle(Palette.textSecondary)
                    
                    VStack(spacing: 10) {
                        ForEach(UserProfile.TrainingEnvironment.allCases, id: \.self) { env in
                            let isSelected = selectedEnvironment == env
                            
                            Button {
                                switchEnvironment(to: env)
                            } label: {
                                HStack(spacing: 14) {
                                    // Icono en círculo translúcido
                                    ZStack {
                                        Circle()
                                            .fill(isSelected ? Palette.burgundy : Palette.matte)
                                            .frame(width: 44, height: 44)
                                            .overlay {
                                                Circle()
                                                    .strokeBorder(isSelected ? Palette.red.opacity(0.7) : Color.white.opacity(0.08), lineWidth: 1)
                                            }
                                        
                                        Image(systemName: env.iconName)
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundStyle(isSelected ? Palette.paper : Palette.textSecondary)
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(env.title)
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundStyle(Palette.paper)
                                        
                                        Text(env.subtitle)
                                            .font(.captionText)
                                            .foregroundStyle(Palette.textSecondary)
                                            .lineLimit(2)
                                    }
                                    
                                    Spacer(minLength: 8)
                                    
                                    ZStack {
                                        Circle()
                                            .strokeBorder(isSelected ? Palette.redHi : Color.white.opacity(0.20), lineWidth: 1.5)
                                            .frame(width: 20, height: 20)
                                        
                                        if isSelected {
                                            Circle()
                                                .fill(Palette.redHi)
                                                .frame(width: 10, height: 10)
                                        }
                                    }
                                }
                                .padding(.vertical, 14)
                                .padding(.horizontal, 16)
                                .frame(minHeight: 64)
                                .background {
                                    if isSelected {
                                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                                            .fill(.ultraThinMaterial)
                                    } else {
                                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                                            .fill(Palette.matte)
                                    }
                                }
                                .overlay {
                                    let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    if isSelected {
                                        shape.strokeBorder(Palette.red.opacity(0.95), lineWidth: 1.5)
                                    } else {
                                        shape.strokeBorder(Color.white.opacity(0.06), lineWidth: 1)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                
                // 4. Revelación progresiva de equipamiento (solo para Casa con equipo)
                if selectedEnvironment == .equipmentHome {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("ACCESORIOS EN CASA")
                            .font(.labelTag)
                            .tracking(0.8)
                            .foregroundStyle(Palette.textSecondary)
                        
                        FlowLayout(spacing: 8) {
                            ForEach(homeEquipmentOptions, id: \.self) { item in
                                let isSelected = selectedEquipment.contains(item)
                                
                                OptionChip(title: item, isSelected: isSelected) {
                                    toggleHomeEquipment(item)
                                }
                            }
                        }
                    }
                    .transition(reduceMotion ? .opacity : .opacity.combined(with: .move(edge: .top)))
                }
                
                // 5. Toggle Modo Silencioso (Pisos / vecinos abajo)
                VStack(spacing: 0) {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(isSilentMode ? Palette.burgundy : Palette.matte)
                                .frame(width: 38, height: 38)
                                .overlay {
                                    Circle()
                                        .strokeBorder(isSilentMode ? Palette.red.opacity(0.6) : Color.white.opacity(0.08), lineWidth: 1)
                                }
                            
                            Image(systemName: "speaker.slash.fill")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(isSilentMode ? Palette.blush : Palette.textTertiary)
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Modo vecinos abajo (sin saltos)")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(Palette.paper)
                            
                            Text("Sustituye saltos por ejercicios de tensión continua")
                                .font(.captionText)
                                .foregroundStyle(Palette.textSecondary)
                        }
                        
                        Spacer()
                        
                        Toggle("", isOn: $isSilentMode)
                            .labelsHidden()
                            .tint(Palette.redHi)
                    }
                    .padding(.vertical, 8)
                }
                .matteCard(cornerRadius: 18, padding: 14)
                
                // Espaciador inferior para garantizar scroll holgado
                Spacer().frame(height: 36)
            }
            .padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 12) {
                Button {
                    onCreatePlan()
                } label: {
                    if isSaving {
                        ProgressView()
                            .tint(Palette.paper)
                            .frame(maxWidth: .infinity)
                    } else {
                        Text("Crear mi plan")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.primaryButton)
                .disabled(!canCreatePlan)
                .opacity(canCreatePlan ? 1.0 : 0.45)
                
                Button("Atrás") {
                    onBack()
                }
                .font(.bodyMedium)
                .foregroundStyle(Palette.textSecondary)
                .frame(minHeight: 44)
            }
            .padding(.top, 14)
            .padding(.bottom, 16)
            .background {
                LinearGradient(
                    colors: [
                        Palette.ink.opacity(0.0),
                        Palette.ink.opacity(0.75),
                        Palette.ink.opacity(0.95),
                        Palette.ink
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea(edges: .bottom)
            }
        }
        .sensoryFeedback(.selection, trigger: daysPerWeek)
        .sensoryFeedback(.selection, trigger: experienceLevel)
        .sensoryFeedback(.selection, trigger: selectedEnvironment)
        .sensoryFeedback(.selection, trigger: selectedEquipment.count)
        .sensoryFeedback(.selection, trigger: isSilentMode)
    }
    
    private func switchEnvironment(to env: UserProfile.TrainingEnvironment) {
        let animation = reduceMotion ? Animation.default : Animation.spring(response: 0.35, dampingFraction: 0.78)
        withAnimation(animation) {
            selectedEnvironment = env
            switch env {
            case .bodyweightHome:
                selectedEquipment = ["Solo peso corporal"]
            case .gym:
                selectedEquipment = ["Gimnasio completo", "Mancuernas", "Barra", "Banco regulable"]
            case .equipmentHome:
                // Si venía de bodyweight o gym, aseguramos al menos Mancuernas por defecto
                if selectedEquipment.contains("Solo peso corporal") || selectedEquipment.contains("Gimnasio completo") || selectedEquipment.isEmpty {
                    selectedEquipment = ["Mancuernas"]
                }
            }
        }
    }
    
    private func toggleHomeEquipment(_ item: String) {
        withAnimation(.easeInOut(duration: 0.18)) {
            // Limpiar cualquier residuo de peso corporal o gimnasio completo
            selectedEquipment.removeAll { $0 == "Solo peso corporal" || $0 == "Gimnasio completo" }
            
            if selectedEquipment.contains(item) {
                selectedEquipment.removeAll { $0 == item }
            } else {
                selectedEquipment.append(item)
            }
        }
    }
}

/// Helper para chips multilínea fluidos
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 350
        var height: CGFloat = 0
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var rowHeight: CGFloat = 0
        
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if currentX + size.width > width {
                currentX = 0
                currentY += rowHeight + spacing
                rowHeight = 0
            }
            rowHeight = max(rowHeight, size.height)
            currentX += size.width + spacing
        }
        height = currentY + rowHeight
        return CGSize(width: width, height: height)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var currentX: CGFloat = bounds.minX
        var currentY: CGFloat = bounds.minY
        var rowHeight: CGFloat = 0
        
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if currentX + size.width > bounds.maxX {
                currentX = bounds.minX
                currentY += rowHeight + spacing
                rowHeight = 0
            }
            view.place(at: CGPoint(x: currentX, y: currentY), proposal: .unspecified)
            rowHeight = max(rowHeight, size.height)
            currentX += size.width + spacing
        }
    }
}

#Preview {
    ZStack {
        AmbientBackground()
        OnboardingStep3View(
            daysPerWeek: .constant(4),
            experienceLevel: .constant(.intermediate),
            selectedEnvironment: .constant(.equipmentHome),
            selectedEquipment: .constant(["Mancuernas", "Barra", "Banco regulable"]),
            isSilentMode: .constant(false),
            onCreatePlan: {},
            onBack: {}
        )
        .padding(.horizontal, 20)
    }
}
