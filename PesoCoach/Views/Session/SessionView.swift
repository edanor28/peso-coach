import SwiftUI

/// Pantalla 7 · Sesión en curso (guia-diseño.md §4 Pantalla 7 y docs/design/07-sesion.png).
/// Temporizador general en tiempo real, registro de series y consejo específico del coach.
struct SessionView: View {
    @Environment(\.services) private var services
    
    var workout: DailyWorkout
    var onClose: () -> Void
    var onSetCompleted: () -> Void
    var onSessionCompleted: (WorkoutSessionRecord) -> Void
    
    @State private var currentKilos: Double = 14.0
    @State private var currentReps: Int = 12
    @State private var isShowingDiscardSheet: Bool = false
    
    private var currentExerciseIndex: Int {
        services.session.state?.currentExerciseIndex ?? 0
    }
    
    private var currentSetIndex: Int {
        services.session.state?.currentSetIndex ?? 0
    }
    
    private var currentExercise: Exercise {
        let activeWorkout = services.session.state?.workout ?? workout
        guard currentExerciseIndex < activeWorkout.exercises.count else {
            return activeWorkout.exercises.first ?? workout.exercises[0]
        }
        return activeWorkout.exercises[currentExerciseIndex]
    }
    
    private var isFinalSetOfWorkout: Bool {
        let activeWorkout = services.session.state?.workout ?? workout
        let isLastExercise = currentExerciseIndex >= activeWorkout.exercises.count - 1
        let isLastSet = currentSetIndex >= currentExercise.sets.count - 1
        return isLastExercise && isLastSet
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            // Barra superior
            HStack {
                    Button {
                        isShowingDiscardSheet = true
                    } label: {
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
                .padding(.top, 12)
                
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
                    Text(isFinalSetOfWorkout ? "Última serie del entrenamiento" : "Después descansas 1:30")
                        .font(.captionText)
                        .foregroundStyle(Palette.textSecondary)
                    
                    Button(isFinalSetOfWorkout ? "Finalizar entrenamiento" : "Serie \(currentSetIndex + 1) hecha") {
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
            .background {
                AmbientBackground(
                    topSpotOffset: CGSize(width: -100, height: -280),
                    bottomSpotOffset: CGSize(width: 100, height: 260)
                )
            }
            .onAppear {
            if !services.session.isSessionActive {
                services.session.startSession(workout: workout)
            }
            updateKilosAndReps()
        }
        .onChange(of: currentExerciseIndex) { _, _ in
            updateKilosAndReps()
        }
        .onChange(of: currentSetIndex) { _, _ in
            updateKilosAndReps()
        }
        .sheet(isPresented: $isShowingDiscardSheet) {
            ConfirmDiscardSessionSheet(
                workoutTitle: workout.title,
                elapsedMinutes: max(0, (services.session.state?.elapsedSeconds ?? 0) / 60),
                completedSets: countCompletedSets(),
                onResume: {
                    isShowingDiscardSheet = false
                },
                onFinishAndSave: {
                    isShowingDiscardSheet = false
                    finishSessionAndOpenSummary()
                },
                onDiscard: {
                    isShowingDiscardSheet = false
                    services.session.discardSession()
                    onClose()
                }
            )
        }
    }
    
    private func updateKilosAndReps() {
        if let set = currentExercise.sets[safe: currentSetIndex] {
            currentKilos = set.targetKilos
            currentReps = set.targetReps
        }
    }
    
    private func countCompletedSets() -> Int {
        let activeWorkout = services.session.state?.workout ?? workout
        return activeWorkout.exercises.reduce(0) { sum, ex in
            sum + ex.sets.filter(\.isCompleted).count
        }
    }
    
    private func completeSet() {
        if isFinalSetOfWorkout {
            finishSessionAndOpenSummary()
        } else {
            services.session.completeCurrentSet(actualKilos: currentKilos, actualReps: currentReps)
            onSetCompleted()
        }
    }
    
    private func finishSessionAndOpenSummary() {
        Task {
            if let record = try? await services.session.finishAndSaveSession(perceivedEffort: nil) {
                onSessionCompleted(record)
            } else {
                onSessionCompleted(WorkoutSessionRecord.mockSummary)
            }
        }
    }
    
    private func skipExercise() {
        let activeWorkout = services.session.state?.workout ?? workout
        if currentExerciseIndex + 1 < activeWorkout.exercises.count {
            if var state = services.session.state {
                state.currentExerciseIndex += 1
                state.currentSetIndex = 0
                services.session.state = state
            }
        } else {
            finishSessionAndOpenSummary()
        }
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

#Preview {
    SessionView(
        workout: WorkoutPlan.mockWeekPlan.days[0],
        onClose: {},
        onSetCompleted: {},
        onSessionCompleted: { _ in }
    )
}
