import SwiftUI

/// Pantalla 11 · Onboarding Paso 3 (guia-diseño.md §4 Pantalla 11 y docs/design/11-onboarding-03.png).
struct OnboardingStep3View: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    @Binding var daysPerWeek: Int
    @Binding var experienceLevel: UserProfile.ExperienceLevel
    @Binding var selectedEquipment: [String]
    
    var isSaving: Bool = false
    var onCreatePlan: () -> Void
    var onBack: () -> Void
    
    private let equipmentOptions = [
        "Mancuernas",
        "Barra",
        "Banco regulable",
        "Gimnasio completo",
        "Solo peso corporal"
    ]
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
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
                    
                    Text("Adaptamos la rutina a tu tiempo y a tu espacio.")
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
                
                // 3. Material disponible
                VStack(alignment: .leading, spacing: 10) {
                    Text("MATERIAL DISPONIBLE")
                        .font(.labelTag)
                        .tracking(0.8)
                        .foregroundStyle(Palette.textSecondary)
                    
                    FlowLayout(spacing: 8) {
                        ForEach(equipmentOptions, id: \.self) { item in
                            let isSelected = selectedEquipment.contains(item)
                            
                            OptionChip(title: item, isSelected: isSelected) {
                                handleEquipmentSelection(item)
                            }
                        }
                    }
                    
                    // Espaciador inferior para garantizar que todos los chips queden 100% visibles y accesibles al hacer scroll
                    Spacer().frame(height: 36)
                }
                .padding(.bottom, 20)
            }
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
                .disabled(selectedEquipment.isEmpty || isSaving)
                .opacity((selectedEquipment.isEmpty || isSaving) ? 0.45 : 1.0)
                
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
        .sensoryFeedback(.selection, trigger: selectedEquipment.count)
    }
    
    private func handleEquipmentSelection(_ item: String) {
        withAnimation(.easeInOut(duration: 0.18)) {
            if item == "Solo peso corporal" {
                if selectedEquipment.contains("Solo peso corporal") {
                    selectedEquipment.removeAll { $0 == item }
                } else {
                    // 1. Al tocar "Solo peso corporal", desmarca automáticamente cualquier otro equipamiento
                    selectedEquipment = ["Solo peso corporal"]
                }
            } else if item == "Gimnasio completo" {
                // 2. Desmarca "Solo peso corporal"
                selectedEquipment.removeAll { $0 == "Solo peso corporal" }
                
                if selectedEquipment.contains("Gimnasio completo") {
                    selectedEquipment.removeAll { $0 == "Gimnasio completo" }
                } else {
                    // 3. Marca o agrupa coherentemente el acceso completo
                    let allGym = ["Mancuernas", "Barra", "Banco regulable", "Gimnasio completo"]
                    for equip in allGym {
                        if !selectedEquipment.contains(equip) {
                            selectedEquipment.append(equip)
                        }
                    }
                }
            } else {
                // Mancuernas, Barra, Banco regulable
                // Si "Solo peso corporal" está activo y el usuario toca cualquier equipamiento de gimnasio, desmarca automáticamente "Solo peso corporal"
                selectedEquipment.removeAll { $0 == "Solo peso corporal" }
                
                if selectedEquipment.contains(item) {
                    selectedEquipment.removeAll { $0 == item }
                    // Si desmarca cualquier básico, ya no tiene gimnasio completo
                    selectedEquipment.removeAll { $0 == "Gimnasio completo" }
                } else {
                    selectedEquipment.append(item)
                    // Si ahora tiene mancuernas, barra y banco, marca también gimnasio completo
                    let basics = ["Mancuernas", "Barra", "Banco regulable"]
                    if basics.allSatisfy({ selectedEquipment.contains($0) }) {
                        if !selectedEquipment.contains("Gimnasio completo") {
                            selectedEquipment.append("Gimnasio completo")
                        }
                    }
                }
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
            selectedEquipment: .constant(["Mancuernas", "Barra", "Banco regulable"]),
            onCreatePlan: {},
            onBack: {}
        )
        .padding(.horizontal, 20)
    }
}
