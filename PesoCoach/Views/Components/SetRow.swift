import SwiftUI

/// Fila de serie en sesión activa (guia-diseño.md §3 SetRow).
/// Número de serie, píldora de kilos, píldora de repeticiones y check de 40 pt.
/// Estados: hecha (check relleno), actual (borde red 60%), pendiente.
struct SetRow: View {
    let setItem: WorkoutSet
    var isCurrent: Bool
    var isBodyweight: Bool = false
    var metricUnit: ExerciseMetricUnit = .reps
    var exerciseName: String = ""
    var onToggleCheck: () -> Void
    var onKilosChange: ((Double) -> Void)? = nil
    var onRepsChange: ((Int) -> Void)? = nil
    
    @State private var isShowingEditSheet: Bool = false
    
    private var unitSuffix: String {
        switch metricUnit {
        case .seconds: return "s"
        case .repsPerSide: return "/lado"
        case .reps: return "reps"
        }
    }
    
    private func formattedKilos(_ value: Double) -> String {
        if value.truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.0f", value)
        } else {
            return String(format: "%.1f", value).replacingOccurrences(of: ".", with: ",")
        }
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Número de serie
            Text("\(setItem.setNumber)")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(isCurrent ? Palette.redText : Palette.textSecondary)
                .frame(width: 20, alignment: .leading)
            
            // Píldora de modalidad / kilos (interactiva si no es ejercicio corporal)
            if isBodyweight {
                Text("Corporal")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Palette.paper)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                    .frame(minHeight: 44)
            } else {
                Button {
                    isShowingEditSheet = true
                } label: {
                    HStack(spacing: 4) {
                        Text(formattedKilos(setItem.actualKilos ?? setItem.targetKilos))
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Palette.paper)
                        Text("kg")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Palette.textSecondary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Ajustar peso: \(formattedKilos(setItem.actualKilos ?? setItem.targetKilos)) kg")
            }
            
            // Píldora de repeticiones / tiempo (interactiva)
            Button {
                isShowingEditSheet = true
            } label: {
                HStack(spacing: 4) {
                    Text("\(setItem.actualReps ?? setItem.targetReps)")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Palette.paper)
                    Text(unitSuffix)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Palette.textSecondary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Ajustar \(metricUnit == .seconds ? "tiempo" : "repeticiones"): \(setItem.actualReps ?? setItem.targetReps) \(unitSuffix)")
            
            Spacer()
            
            // Check button de 40 pt visuales con área táctil accesible mínima de 44x44 pt
            Button(action: onToggleCheck) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(setItem.isCompleted ? Palette.red : Color.clear)
                        .frame(width: 40, height: 40)
                        .overlay {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(
                                    setItem.isCompleted ? Palette.red : (isCurrent ? Palette.red.opacity(0.60) : Color.white.opacity(0.14)),
                                    lineWidth: isCurrent ? 2 : 1
                                )
                        }
                    
                    if setItem.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 6)
        .sheet(isPresented: $isShowingEditSheet) {
            QuickSetEditSheet(
                exerciseName: exerciseName,
                setNumber: setItem.setNumber,
                isBodyweight: isBodyweight,
                metricUnit: metricUnit,
                initialKilos: setItem.actualKilos ?? setItem.targetKilos,
                initialReps: setItem.actualReps ?? setItem.targetReps,
                onConfirm: { newKilos, newReps in
                    if !isBodyweight {
                        onKilosChange?(newKilos)
                    }
                    onRepsChange?(newReps)
                }
            )
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        SetRow(
            setItem: WorkoutSet(setNumber: 1, targetKilos: 14, targetReps: 12, isCompleted: true),
            isCurrent: false,
            onToggleCheck: {}
        )
        SetRow(
            setItem: WorkoutSet(setNumber: 2, targetKilos: 14, targetReps: 12, isCompleted: false),
            isCurrent: true,
            onToggleCheck: {}
        )
        SetRow(
            setItem: WorkoutSet(setNumber: 3, targetKilos: 14, targetReps: 12, isCompleted: false),
            isCurrent: false,
            onToggleCheck: {}
        )
    }
    .matteCard()
    .padding()
    .background(Palette.ink)
}
