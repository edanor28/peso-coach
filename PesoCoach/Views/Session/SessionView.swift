import SwiftUI

/// Pantalla 7 · Sesión en curso (guia-diseño.md §4 Pantalla 7 y docs/design/07-sesion.png).
/// Temporizador general en tiempo real, registro de series y consejo específico del coach.
struct SessionView: View {
    @Environment(\.services) private var services
    
    var workout: DailyWorkout
    var onClose: () -> Void
    var onSetCompleted: () -> Void
    
    @State private var currentExerciseIndex: Int = 1 // Ejercicio 2 de 4 (Zancadas alternas)
    @State private var currentSetIndex: Int = 1      // Serie 2 de 3
    @State private var currentKilos: Double = 14.0
    @State private var currentReps: Int = 12
    
    private var currentExercise: Exercise {
        guard currentExerciseIndex < workout.exercises.count else {
            return workout.exercises[0]
        }
        return workout.exercises[currentExerciseIndex]
    }
    
    var body: some View {
        ZStack {
            AmbientBackground(
                topSpotOffset: CGSize(width: -100, height: -280),
                bottomSpotOffset: CGSize(width: 100, height: 260)
            )
            
            VStack(alignment: .leading, spacing: 18) {
                // Barra superior
                HStack {
                    Button(action: onClose) {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(Palette.paper)
                            .frame(width: 44, height: 44)
                            .background(Color.white.opacity(0.08), in: Circle())
                    }
                    .buttonStyle(.plain)
                    
                    Spacer()
                    
                    VStack(spacing: 2) {
                        Text(workout.title)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Palette.paper)
                        Text("Ejercicio \(currentExerciseIndex + 1) de \(workout.exercises.count)")
                            .font(.captionText)
                            .foregroundStyle(Palette.textSecondary)
                    }
                    
                    Spacer()
                    
                    // Cronómetro real en marcha
                    HStack(spacing: 4) {
                        Image(systemName: "stopwatch")
                            .font(.system(size: 13))
                            .foregroundStyle(Palette.redText)
                        Text(services.session.formattedElapsed)
                            .font(.system(size: 14, weight: .semibold).monospacedDigit())
                            .foregroundStyle(Palette.paper)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.08), in: Capsule())
                }
                .padding(.top, 16)
                
                // Segmentos de progreso de ejercicios
                ProgressSegments(totalSegments: workout.exercises.count, currentStep: currentExerciseIndex + 1)
                
                // Titular del ejercicio actual
                VStack(alignment: .leading, spacing: 4) {
                    SerifHeadline(text: "\(currentExercise.name.components(separatedBy: " ").first ?? "") *\(currentExercise.name.components(separatedBy: " ").dropFirst().joined(separator: " "))*")
                    
                    Text("Mancuernas de \(String(format: "%.0f", currentKilos)) kg · \(currentReps) repeticiones por pierna")
                        .font(.bodyText)
                        .foregroundStyle(Palette.textSecondary)
                }
                .padding(.top, 4)
                
                // Consejo del Coach IA
                CoachTip(tip: currentExercise.coachTip)
                
                // Lista de series
                VStack(alignment: .leading, spacing: 10) {
                    // Cabecera
                    HStack {
                        Text("#")
                            .frame(width: 20, alignment: .leading)
                        Text("KILOS")
                            .frame(width: 70, alignment: .leading)
                        Text("REPS")
                            .frame(width: 70, alignment: .leading)
                        Spacer()
                        Text("ESTADO")
                    }
                    .font(.labelTag)
                    .tracking(0.8)
                    .foregroundStyle(Palette.textSecondary)
                    .padding(.horizontal, 14)
                    
                    VStack(spacing: 0) {
                        ForEach(Array(currentExercise.sets.enumerated()), id: \.element.id) { index, setItem in
                            SetRow(
                                setItem: setItem,
                                isCurrent: index == currentSetIndex,
                                onToggleCheck: {
                                    if index == currentSetIndex {
                                        completeSet()
                                    }
                                }
                            )
                            
                            if index < currentExercise.sets.count - 1 {
                                MatteDivider()
                            }
                        }
                    }
                    .matteCard(cornerRadius: 20, padding: 14)
                }
                
                Spacer()
                
                // Pie: Aviso de descanso y botón primario
                VStack(spacing: 12) {
                    Text("Después descansas 1:30")
                        .font(.captionText)
                        .foregroundStyle(Palette.textSecondary)
                    
                    Button("Serie \(currentSetIndex + 1) hecha") {
                        completeSet()
                    }
                    .buttonStyle(.primaryButton)
                    
                    Button("Saltar ejercicio") {
                        skipExercise()
                    }
                    .font(.bodyMedium)
                    .foregroundStyle(Palette.textSecondary)
                }
                .padding(.bottom, 24)
            }
            .padding(.horizontal, 20)
        }
        .onAppear {
            if !services.session.isSessionActive {
                services.session.startSession(workout: workout)
            }
        }
    }
    
    private func completeSet() {
        services.session.completeCurrentSet(actualKilos: currentKilos, actualReps: currentReps)
        onSetCompleted()
    }
    
    private func skipExercise() {
        if currentExerciseIndex + 1 < workout.exercises.count {
            currentExerciseIndex += 1
            currentSetIndex = 0
        } else {
            onClose()
        }
    }
}

#Preview {
    SessionView(
        workout: WorkoutPlan.mockWeekPlan.days[0],
        onClose: {},
        onSetCompleted: {}
    )
}
