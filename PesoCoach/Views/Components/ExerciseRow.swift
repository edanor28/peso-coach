import SwiftUI

/// Fila de ejercicio en lista mate (guia-diseño.md §3 ExerciseRow).
/// Check de 26 pt, nombre, detalle, valor a la derecha.
/// Hecho = tachado + texto secundario.
struct ExerciseRow: View {
    let exercise: Exercise
    var onToggleCheck: (() -> Void)? = nil
    var onRowTap: (() -> Void)? = nil
    
    var body: some View {
        HStack(spacing: 14) {
            // Check de 26 pt (interactivo solo si onToggleCheck != nil)
            if let onToggleCheck {
                Button {
                    onToggleCheck()
                } label: {
                    checkIndicator
                }
                .buttonStyle(.plain)
            } else {
                checkIndicator
            }
            
            // Textos
            VStack(alignment: .leading, spacing: 3) {
                Text(exercise.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(exercise.isCompleted ? Palette.textSecondary : Palette.paper)
                    .strikethrough(exercise.isCompleted, color: Palette.textTertiary)
                
                Text(exercise.summary)
                    .font(.captionText)
                    .foregroundStyle(Palette.textSecondary)
            }
            
            Spacer()
            
            // Valor objetivo / kilos a la derecha
            Text(exercise.targetValueText)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(exercise.isCompleted ? Palette.textTertiary : Palette.textSecondary)
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .onTapGesture {
            onRowTap?()
        }
    }
    
    private var checkIndicator: some View {
        ZStack {
            Circle()
                .fill(exercise.isCompleted ? Palette.red : Color.clear)
                .frame(width: 26, height: 26)
                .overlay {
                    Circle()
                        .strokeBorder(exercise.isCompleted ? Palette.red : Palette.borderSubtle, lineWidth: 1.5)
                }
            
            if exercise.isCompleted {
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Palette.paper)
            }
        }
        .frame(width: 44, height: 44) // Área táctil accesible mínima 44 pt
    }
}

#Preview {
    VStack {
        ExerciseRow(
            exercise: Exercise(
                name: "Sentadilla búlgara",
                summary: "3 series · 10 reps",
                targetValueText: "16 kg",
                coachTip: "",
                isCompleted: true
            )
        )
        MatteDivider()
        ExerciseRow(
            exercise: Exercise(
                name: "Zancadas alternas",
                summary: "3 series · 12 reps",
                targetValueText: "14 kg",
                coachTip: "",
                isCompleted: false
            )
        )
    }
    .matteCard()
    .padding()
    .background(Palette.ink)
}
