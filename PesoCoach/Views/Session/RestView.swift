import SwiftUI

/// Pantalla 8 · Descanso (guia-diseño.md §4 Pantalla 8 y docs/design/08-descanso.png).
/// Temporizador circular de descanso activo en tiempo real con microajuste de ±15 s
/// y vista previa de la siguiente serie a ejecutar.
struct RestView: View {
    @Environment(\.services) private var services
    
    var onRestFinished: () -> Void
    var onClose: () -> Void
    
    @State private var restCompletedTrigger: Int = 0
    
    private var state: WorkoutSessionState? {
        services.session.state
    }
    
    private var nextPreview: (exerciseName: String, setNumber: Int, totalSets: Int, kilos: Double, reps: Int) {
        state?.nextSetPreview ?? ("Zancadas alternas", 3, 3, 14.0, 12)
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // Barra superior
            HStack {
                    Button {
                        services.notifications.cancelRestTimerNotification()
                        onClose()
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
                        Text(state?.workout.title ?? "Pierna y glúteo")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Palette.paper)
                        Text("Ejercicio \((state?.currentExerciseIndex ?? 1) + 1) de \((state?.workout.exercises.count ?? 4))")
                            .font(.captionText)
                            .foregroundStyle(Palette.textSecondary)
                    }
                    
                    Spacer()
                    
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
                
                // Progreso de ejercicios
                ProgressSegments(
                    totalSegments: state?.workout.exercises.count ?? 4,
                    currentStep: (state?.currentExerciseIndex ?? 1) + 1
                )
                
                // Titular de descanso
                VStack(spacing: 6) {
                    SerifHeadline(text: "Descansa *un poco.*")
                    
                    Text("Baja pulsaciones y bebe un sorbo de agua.")
                        .font(.bodyText)
                        .foregroundStyle(Palette.textSecondary)
                }
                .padding(.top, 8)
                
                // Disco de temporizador de cristal
                RestTimerDisc(
                    remainingSeconds: state?.restRemainingSeconds ?? 42,
                    totalSeconds: state?.restTotalSeconds ?? 90
                )
                .padding(.vertical, 6)
                
                // Botones de ajuste de tiempo ±15 s con área táctil accesible de 44x44 pt
                HStack(spacing: 16) {
                    Button {
                        services.session.adjustRest(by: -15)
                        let remaining = services.session.state?.restRemainingSeconds ?? 0
                        services.notifications.scheduleRestTimerNotification(seconds: remaining, nextExerciseName: nextPreview.exerciseName)
                    } label: {
                        Text("−15 s")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Palette.paper)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(Color.white.opacity(0.08), in: Capsule())
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    
                    Button {
                        services.session.adjustRest(by: 15)
                        let remaining = services.session.state?.restRemainingSeconds ?? 0
                        services.notifications.scheduleRestTimerNotification(seconds: remaining, nextExerciseName: nextPreview.exerciseName)
                    } label: {
                        Text("+15 s")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Palette.paper)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(Color.white.opacity(0.08), in: Capsule())
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                
                Spacer()
                
                // Tarjeta de la siguiente serie
                HStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("SIGUIENTE · SERIE \(nextPreview.setNumber) DE \(nextPreview.totalSets)")
                            .font(.labelTag)
                            .tracking(0.8)
                            .foregroundStyle(Palette.redText)
                        
                        Text(nextPreview.exerciseName)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Palette.paper)
                    }
                    
                    Spacer()
                    
                    Text("\(String(format: "%.0f", nextPreview.kilos)) kg × \(nextPreview.reps)")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Palette.paper)
                }
                .padding(16)
                .matteCard(cornerRadius: 20, padding: 0)
                
                // Botón primario Saltar descanso
                Button("Saltar descanso") {
                    services.notifications.cancelRestTimerNotification()
                    services.session.skipRest()
                    onRestFinished()
                }
                .buttonStyle(.primaryButton)
                .padding(.bottom, 24)
            }
            .padding(.horizontal, 20)
            .background {
                AmbientBackground(
                    topSpotOffset: CGSize(width: 80, height: -240),
                    bottomSpotOffset: CGSize(width: -100, height: 260)
                )
            }
            .onChange(of: services.session.isResting) { _, isResting in
                if !isResting {
                    services.notifications.cancelRestTimerNotification()
                    onRestFinished()
                }
            }
            .onChange(of: state?.restRemainingSeconds) { oldValue, newValue in
                if newValue == 0 && (oldValue ?? 0) > 0 {
                    restCompletedTrigger += 1
                }
            }
            .sensoryFeedback(.success, trigger: restCompletedTrigger)
            .onAppear {
                let remaining = state?.restRemainingSeconds ?? 90
                services.notifications.scheduleRestTimerNotification(seconds: remaining, nextExerciseName: nextPreview.exerciseName)
            }
    }
}

#Preview {
    RestView(onRestFinished: {}, onClose: {})
}
