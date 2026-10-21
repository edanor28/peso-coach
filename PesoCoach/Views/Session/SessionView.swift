import SwiftUI

/// Pantalla 7 · Sesión en curso (guia-diseño.md §4 Pantalla 7 y docs/design/07-sesion.png).
/// Temporizador general en tiempo real, registro de series y consejo específico del coach.
struct SessionView: View {
    @Environment(\.services) private var services
    
    var workout: DailyWorkout
    var onClose: () -> Void
    var onSetCompleted: () -> Void
    var onSessionCompleted: (WorkoutSessionRecord, DailyWorkout) -> Void
    
    @State private var currentKilos: Double = 14.0
    @State private var currentReps: Int = 12
    @State private var isShowingDiscardSheet: Bool = false
    @State private var isShowingGuideSheet: Bool = false
    @State private var isShowingMetronome: Bool = false
    @State private var isShowingSaveErrorAlert: Bool = false
    @State private var setCompletedTrigger: Int = 0
    @State private var sessionFinishedTrigger: Int = 0
    
    private var sessionWorkout: DailyWorkout {
        services.session.state?.workout ?? workout
    }
    
    private var currentExerciseIndex: Int {
        services.session.state?.currentExerciseIndex ?? 0
    }
    
    private var currentSetIndex: Int {
        services.session.state?.currentSetIndex ?? 0
    }
    
    private var currentExercise: Exercise {
        guard currentExerciseIndex < sessionWorkout.exercises.count else {
            return sessionWorkout.exercises.first ?? workout.exercises[0]
        }
        return sessionWorkout.exercises[currentExerciseIndex]
    }
    
    private var isFinalSetOfWorkout: Bool {
        let isLastExercise = currentExerciseIndex >= sessionWorkout.exercises.count - 1
        let isLastSet = currentSetIndex >= currentExercise.sets.count - 1
        return isLastExercise && isLastSet
    }
    
    private var isBodyweightExercise: Bool {
        currentExercise.isBodyweight || currentKilos == 0 || (currentExercise.sets.first?.targetKilos ?? 0) == 0
    }
    
    private var currentKilosText: String {
        if isBodyweightExercise {
            return "Peso corporal"
        }
        let formatted = currentKilos.truncatingRemainder(dividingBy: 1) == 0
            ? String(format: "%.0f", currentKilos)
            : String(format: "%.1f", currentKilos).replacingOccurrences(of: ".", with: ",")
        return "\(formatted) kg"
    }
    
    private var exerciseSubtitle: String {
        let prescriptionText: String
        switch currentExercise.metricUnit {
        case .seconds:
            prescriptionText = "\(currentReps) segundos"
        case .repsPerSide:
            prescriptionText = "\(currentReps) repeticiones por pierna"
        case .reps:
            prescriptionText = "\(currentReps) repeticiones"
        }
        
        if isBodyweightExercise {
            return "Peso corporal · \(prescriptionText)"
        } else {
            return "Mancuernas de \(String(format: "%.0f", currentKilos)) kg · \(prescriptionText)"
        }
    }
    
    private var currentSetRestSeconds: Int {
        currentExercise.sets[safe: currentSetIndex]?.restSeconds ?? 90
    }
    
    private var formattedCurrentSetRest: String {
        let mins = currentSetRestSeconds / 60
        let secs = currentSetRestSeconds % 60
        return String(format: "%d:%02d", mins, secs)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Barra superior fija respetando safe area
            headerView
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 12)
            
            // Segmentos de progreso de ejercicios fijos
            ProgressSegments(totalSegments: sessionWorkout.exercises.count, currentStep: currentExerciseIndex + 1)
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            
            // Contenido con scroll dinámico
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    // Titular del ejercicio actual con acceso a Guía Técnica
                    HStack(alignment: .firstTextBaseline) {
                        SerifHeadline(text: serifHighlightedLastWord(currentExercise.name))
                        
                        Spacer()
                        
                        Button {
                            isShowingGuideSheet = true
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "questionmark.circle.fill")
                                    .font(.system(size: 13, weight: .semibold))
                                Text("Ver técnica")
                                    .font(.system(size: 12, weight: .semibold))
                            }
                            .foregroundStyle(Palette.blush)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Palette.burgundy.opacity(0.40), in: Capsule())
                            .overlay {
                                Capsule().strokeBorder(Palette.red.opacity(0.30), lineWidth: 1)
                            }
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Ver técnica de \(currentExercise.name)")
                    }
                    .padding(.top, 4)
                    
                    Text(exerciseSubtitle)
                        .font(.bodyText)
                        .foregroundStyle(Palette.textSecondary)
                    
                    // Consejo del Coach IA
                    CoachTip(tip: currentExercise.coachTip)
                    
                    // Lista de series
                    VStack(alignment: .leading, spacing: 10) {
                        // Cabecera adaptativa (Corporal vs Kilos)
                        HStack {
                            Text("#")
                                .frame(width: 20, alignment: .leading)
                            if !isBodyweightExercise {
                                Text("KILOS")
                                    .frame(width: 70, alignment: .leading)
                            }
                            Text(currentExercise.metricUnit == .seconds ? "TIEMPO" : "REPS")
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
                                    isBodyweight: isBodyweightExercise,
                                    metricUnit: currentExercise.metricUnit,
                                    exerciseName: currentExercise.name,
                                    onToggleCheck: {
                                        if index == currentSetIndex {
                                            completeSet()
                                        }
                                    },
                                    onKilosChange: { newKilos in
                                        handleKilosChange(for: index, newKilos: newKilos)
                                    },
                                    onRepsChange: { newReps in
                                        handleRepsChange(for: index, newReps: newReps)
                                    }
                                )
                                
                                if index < currentExercise.sets.count - 1 {
                                    MatteDivider()
                                }
                            }
                        }
                        .matteCard(cornerRadius: 20, padding: 14)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 4)
                .padding(.bottom, 20)
            }
        }
        .safeAreaInset(edge: .bottom) {
            bottomFooterView
        }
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
        .sensoryFeedback(.impact(weight: .medium), trigger: setCompletedTrigger)
        .sensoryFeedback(.success, trigger: sessionFinishedTrigger)
        .sheet(isPresented: $isShowingDiscardSheet) {
            ConfirmDiscardSessionSheet(
                workoutTitle: sessionWorkout.title,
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
        .sheet(isPresented: $isShowingGuideSheet) {
            ExerciseGuideSheet(exercise: currentExercise)
        }
        .fullScreenCover(isPresented: $isShowingMetronome) {
            TempoMetronomeView(
                exercise: currentExercise,
                setNumber: currentSetIndex + 1,
                targetRepsOrSeconds: currentReps,
                kilosText: currentKilosText,
                onComplete: { completedCount in
                    isShowingMetronome = false
                    currentReps = completedCount
                    completeSet()
                },
                onCancel: {
                    isShowingMetronome = false
                }
            )
        }
        .alert(
            "Error al guardar",
            isPresented: $isShowingSaveErrorAlert
        ) {
            Button("Aceptar", role: .cancel) {}
        } message: {
            Text(AppError.sessionSaveFailed.errorDescription ?? "Hubo un problema al guardar el entrenamiento en tu historial.")
        }
    }
    
    private var headerView: some View {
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
            .fixedSize()
            
            Spacer(minLength: 8)
            
            VStack(spacing: 2) {
                Text(sessionWorkout.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Palette.paper)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .layoutPriority(1)
                Text("Ejercicio \(currentExerciseIndex + 1) de \(sessionWorkout.exercises.count)")
                    .font(.captionText)
                    .foregroundStyle(Palette.textSecondary)
                    .lineLimit(1)
            }
            
            Spacer(minLength: 8)
            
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
            .fixedSize()
        }
    }
    
    private var bottomFooterView: some View {
        VStack(spacing: 10) {
            Text(isFinalSetOfWorkout ? "Última serie del entrenamiento" : "Después descansas \(formattedCurrentSetRest)")
                .font(.captionText)
                .foregroundStyle(Palette.textSecondary)
            
            // Botón primario: Hacer serie con Coach (Metrónomo de ritmo sensorial o temporizador)
            Button {
                isShowingMetronome = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: currentExercise.isTimed ? "stopwatch.fill" : "metronome.fill")
                        .font(.system(size: 15, weight: .semibold))
                    Text(currentExercise.isTimed ? "Hacer tiempo con Coach" : "Hacer serie con Coach")
                        .font(.system(size: 16, weight: .bold))
                }
            }
            .buttonStyle(.primaryButton)
            
            // Botón secundario: Check directo para veteranos
            Button(isFinalSetOfWorkout ? "Finalizar sin coach" : "Serie \(currentSetIndex + 1) hecha") {
                completeSet()
            }
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(Palette.paper.opacity(0.85))
            .frame(minHeight: 44)
            
            Button("Saltar ejercicio") {
                skipExercise()
            }
            .font(.captionText)
            .foregroundStyle(Palette.textSecondary)
        }
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 12)
        .background {
            LinearGradient(
                stops: [
                    .init(color: Palette.ink.opacity(0.0), location: 0.0),
                    .init(color: Palette.ink.opacity(0.70), location: 0.35),
                    .init(color: Palette.ink.opacity(0.95), location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea(edges: .bottom)
        }
    }
    
    private func updateKilosAndReps() {
        if let set = currentExercise.sets[safe: currentSetIndex] {
            currentKilos = set.actualKilos ?? set.targetKilos
            currentReps = set.actualReps ?? set.targetReps
        }
    }
    
    private func handleKilosChange(for index: Int, newKilos: Double) {
        if index == currentSetIndex {
            currentKilos = newKilos
        }
        services.session.updateSet(
            exerciseIndex: currentExerciseIndex,
            setIndex: index,
            actualKilos: newKilos,
            actualReps: nil
        )
    }
    
    private func handleRepsChange(for index: Int, newReps: Int) {
        if index == currentSetIndex {
            currentReps = newReps
        }
        services.session.updateSet(
            exerciseIndex: currentExerciseIndex,
            setIndex: index,
            actualKilos: nil,
            actualReps: newReps
        )
    }
    
    private func countCompletedSets() -> Int {
        sessionWorkout.exercises.reduce(0) { sum, ex in
            sum + ex.sets.filter(\.isCompleted).count
        }
    }
    
    private func completeSet() {
        setCompletedTrigger += 1
        services.session.completeCurrentSet(actualKilos: currentKilos, actualReps: currentReps)
        if isFinalSetOfWorkout {
            finishSessionAndOpenSummary()
        } else {
            onSetCompleted()
        }
    }
    
    private func finishSessionAndOpenSummary() {
        sessionFinishedTrigger += 1
        let completedWorkout = sessionWorkout
        Task {
            do {
                let record = try await services.session.finishAndSaveSession(perceivedEffort: nil)
                onSessionCompleted(record, completedWorkout)
            } catch {
                #if DEBUG
                print("Error al guardar sesión: \(error.localizedDescription)")
                #endif
                isShowingSaveErrorAlert = true
            }
        }
    }
    
    private func skipExercise() {
        if currentExerciseIndex + 1 < sessionWorkout.exercises.count {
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
        onSessionCompleted: { _, _ in }
    )
}
