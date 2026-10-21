import SwiftUI

enum TabItem: String, CaseIterable, Identifiable {
    case hoy = "Hoy"
    case plan = "Plan"
    case progreso = "Progreso"
    case perfil = "Perfil"
    
    var id: String { rawValue }
    
    var iconName: String {
        switch self {
        case .hoy:
            return "flame"
        case .plan:
            return "calendar"
        case .progreso:
            return "chart.line.uptrend.xyaxis"
        case .perfil:
            return "person"
        }
    }
}

/// Tab bar flotante de cristal según guia-diseño.md §2.5 y §3:
/// 353 × 68 pt, radio 34, a 24 pt del borde inferior.
/// El ítem seleccionado lleva cápsula blanca al 12% con borde al 20%.
struct FloatingTabBar: View {
    @Binding var selectedTab: TabItem
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(TabItem.allCases) { tab in
                let isSelected = selectedTab == tab
                
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.iconName)
                            .font(.system(size: 20, weight: isSelected ? .semibold : .regular))
                            .foregroundStyle(isSelected ? Palette.redText : Palette.textSecondary)
                        
                        Text(tab.rawValue)
                            .font(.system(size: 11, weight: isSelected ? .semibold : .medium))
                            .foregroundStyle(isSelected ? Palette.paper : Palette.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 26, style: .continuous)
                                .fill(Color.white.opacity(0.12))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.20), lineWidth: 1)
                                }
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(6)
        .frame(maxWidth: 360)
        .frame(height: 68)
        .background {
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .fill(Palette.ink.opacity(0.55))
        }
        .glassCard(cornerRadius: 34, padding: 0)
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
    }
}

#Preview {
    ZStack(alignment: .bottom) {
        AmbientBackground()
        FloatingTabBar(selectedTab: .constant(.hoy))
    }
}
