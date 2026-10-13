import SwiftUI

enum WeightRange: String, CaseIterable, Identifiable {
    case oneWeek = "1S"
    case oneMonth = "1M"
    case threeMonths = "3M"
    case sixMonths = "6M"
    case all = "Todo"
    
    var id: String { rawValue }
}

/// Selector de rango temporal en cápsula segmentada (guia-diseño.md §3 RangeSegmented).
struct RangeSegmented: View {
    @Binding var selectedRange: WeightRange
    
    var body: some View {
        HStack(spacing: 2) {
            ForEach(WeightRange.allCases) { range in
                let isSelected = selectedRange == range
                
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        selectedRange = range
                    }
                } label: {
                    Text(range.rawValue)
                        .font(.system(size: 13, weight: isSelected ? .semibold : .medium))
                        .foregroundStyle(isSelected ? Palette.paper : Palette.textSecondary)
                        .padding(.vertical, 6)
                        .padding(.horizontal, 12)
                        .background {
                            if isSelected {
                                Capsule(style: .continuous)
                                    .fill(Color.white.opacity(0.13))
                                    .overlay {
                                        Capsule(style: .continuous)
                                            .strokeBorder(Color.white.opacity(0.20), lineWidth: 1)
                                    }
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Color.white.opacity(0.05), in: Capsule(style: .continuous))
    }
}

#Preview {
    RangeSegmented(selectedRange: .constant(.oneMonth))
        .padding()
        .background(Palette.ink)
}
