import SwiftUI

/// Tira semanal de 7 días (guia-diseño.md §3 DayStrip).
/// Cápsulas con letra del día, número y estado (hecho, hoy, plan, descanso).
/// El día seleccionado lleva cristal flotante con borde rojo.
struct DayStrip: View {
    let days: [DailyWorkout]
    @Binding var selectedDayId: String
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(days) { day in
                let isSelected = day.id == selectedDayId
                let isToday = day.id == WorkoutPlan.currentDayId()
                let isDone = day.status == .done
                let isRest = day.status == .rest
                
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        selectedDayId = day.id
                    }
                } label: {
                    VStack(spacing: 6) {
                        Text(day.dayOfWeekLetter)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(isToday ? Palette.redText : (isSelected ? Palette.paper : Palette.textSecondary))
                        
                        // Estado o icono
                        Group {
                            if isDone {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(Palette.redText)
                            } else if isRest {
                                Image(systemName: "moon.fill")
                                    .font(.system(size: 11))
                                    .foregroundStyle(Palette.textTertiary)
                            } else if isToday {
                                Circle()
                                    .fill(Palette.redHi)
                                    .frame(width: 7, height: 7)
                            } else {
                                Circle()
                                    .fill(Color.white.opacity(0.28))
                                    .frame(width: 6, height: 6)
                            }
                        }
                        .frame(height: 14)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 78)
                    .background {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(.ultraThinMaterial)
                        } else {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(Palette.matte)
                        }
                    }
                    .overlay {
                        let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
                        if isSelected {
                            shape.strokeBorder(Palette.red.opacity(0.95), lineWidth: 1.5)
                        } else if isToday {
                            shape.strokeBorder(Palette.red.opacity(0.50), lineWidth: 1)
                        } else {
                            shape.strokeBorder(Color.white.opacity(0.06), lineWidth: 1)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    DayStrip(days: WorkoutPlan.mockWeekPlan.days, selectedDayId: .constant("day_lunes"))
        .padding()
        .background(Palette.ink)
}
