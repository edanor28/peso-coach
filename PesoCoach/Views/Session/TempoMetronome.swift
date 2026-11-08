import SwiftUI
import Observation
import UIKit

/// Fases del ciclo de una repetición cadenciada (Tempo de la repetición).
enum TempoPhase: String, Equatable {
    case eccentric = "Bajando"      // Fase excéntrica: controlando la gravedad
    case isometric = "Pausa"        // Fase isométrica: contracción o pausa estática en el fondo
    case concentric = "Subiendo"    // Fase concéntrica: empuje o tirón explosivo
    case hold = "Mantén la postura" // Para ejercicios isométricos puros (planchas)
    
    var instructionCue: String {
        switch self {
        case .eccentric: return "Baja despacio y controlado"
        case .isometric: return "Aguanta la tensión abajo"
        case .concentric: return "Empuja con fuerza y exhala"
        case .hold: return "Core apretado, respira constante"
        }
    }
}

/// Gestor reactivo de cadencia y metrónomo háptico (Propuesta de Subagente 4).
@MainActor
@Observable
final class TempoMetronomeManager {
    var exercise: Exercise
    var targetRepsOrSeconds: Int
    var isTimedExercise: Bool
    
    var currentRep: Int = 1
    var phase: TempoPhase = .eccentric
    var phaseSecondsRemaining: Int = 3
    var totalElapsedSeconds: Int = 0
    var timedSecondsRemaining: Int = 30
    
    var isRunning: Bool = false
    var isPaused: Bool = false
    var isFinished: Bool = false
    
    private var timer: Timer?
    private var lightHaptic = UIImpactFeedbackGenerator(style: .light)
    private var mediumHaptic = UIImpactFeedbackGenerator(style: .medium)
    private var heavyHaptic = UIImpactFeedbackGenerator(style: .heavy)
    private var notificationHaptic = UINotificationFeedbackGenerator()
    
    var onCompleted: ((Int) -> Void)?
    
    init(exercise: Exercise, targetRepsOrSeconds: Int, onCompleted: ((Int) -> Void)? = nil) {
        self.exercise = exercise
        self.targetRepsOrSeconds = targetRepsOrSeconds
        self.isTimedExercise = exercise.isTimed
        self.onCompleted = onCompleted
        
        let guide = exercise.resolvedGuide
        if isTimedExercise {
            self.phase = .hold
            self.timedSecondsRemaining = targetRepsOrSeconds
            self.phaseSecondsRemaining = targetRepsOrSeconds
        } else {
            self.phase = .eccentric
            self.phaseSecondsRemaining = max(1, guide.tempoEccentricSeconds)
        }
    }
    
    func start() {
        guard !isRunning else { return }
        isRunning = true
        isPaused = false
        isFinished = false
        
        lightHaptic.prepare()
        mediumHaptic.prepare()
        heavyHaptic.prepare()
        
        triggerHapticForCurrentPhase()
        
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.tick()
            }
        }
    }
    
    func pauseOrResume() {
        if isPaused {
            isPaused = false
        } else {
            isPaused = true
        }
    }
    
    func stop() {
        timer?.invalidate()
        timer = nil
        isRunning = false
    }
    
    func finishEarly() {
        stop()
        isFinished = true
        notificationHaptic.notificationOccurred(.success)
        let completedUnits = isTimedExercise ? (targetRepsOrSeconds - timedSecondsRemaining) : currentRep
        onCompleted?(completedUnits)
    }
    
    private func tick() {
        guard isRunning, !isPaused, !isFinished else { return }
        
        totalElapsedSeconds += 1
        
        if isTimedExercise {
            // Modo Isométrico (ej. Plancha)
            if timedSecondsRemaining > 1 {
                timedSecondsRemaining -= 1
                lightHaptic.impactOccurred(intensity: 0.7)
            } else {
                timedSecondsRemaining = 0
                stop()
                isFinished = true
                notificationHaptic.notificationOccurred(.success)
                onCompleted?(targetRepsOrSeconds)
            }
            return
        }
        
        // Modo Repeticiones con Cadencia (Excéntrico -> Isométrico -> Concéntrico)
        let guide = exercise.resolvedGuide
        if phaseSecondsRemaining > 1 {
            phaseSecondsRemaining -= 1
            lightHaptic.impactOccurred(intensity: 0.6)
        } else {
            advancePhase(guide: guide)
        }
    }
    
    private func advancePhase(guide: ExerciseTechnicalGuide) {
        switch phase {
        case .eccentric:
            phase = .isometric
            phaseSecondsRemaining = max(1, guide.tempoIsometricSeconds)
            mediumHaptic.impactOccurred()
            
        case .isometric:
            phase = .concentric
            phaseSecondsRemaining = max(1, guide.tempoConcentricSeconds)
            heavyHaptic.impactOccurred()
            
        case .concentric:
            if currentRep < targetRepsOrSeconds {
                currentRep += 1
                phase = .eccentric
                phaseSecondsRemaining = max(1, guide.tempoEccentricSeconds)
                lightHaptic.impactOccurred(intensity: 0.9)
            } else {
                // Serie completada al 100%
                stop()
                isFinished = true
                notificationHaptic.notificationOccurred(.success)
                onCompleted?(targetRepsOrSeconds)
            }
            
        case .hold:
            break
        }
    }
    
    private func triggerHapticForCurrentPhase() {
        switch phase {
        case .eccentric:
            lightHaptic.impactOccurred()
        case .isometric:
            mediumHaptic.impactOccurred()
        case .concentric:
            heavyHaptic.impactOccurred()
        case .hold:
            mediumHaptic.impactOccurred()
        }
    }
}

/// Vista modal de enfoque para ejecutar la serie guiada por el metrónomo háptico (Propuesta de Subagente 4).
struct TempoMetronomeView: View {
    @Environment(\.dismiss) private var dismiss
    
    var exercise: Exercise
    var setNumber: Int
    var targetRepsOrSeconds: Int
    var kilosText: String
    var onComplete: (Int) -> Void
    var onCancel: () -> Void
    
    @State private var manager: TempoMetronomeManager
    
    init(
        exercise: Exercise,
        setNumber: Int,
        targetRepsOrSeconds: Int,
        kilosText: String,
        onComplete: @escaping (Int) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.exercise = exercise
        self.setNumber = setNumber
        self.targetRepsOrSeconds = targetRepsOrSeconds
        self.kilosText = kilosText
        self.onComplete = onComplete
        self.onCancel = onCancel
        _manager = State(initialValue: TempoMetronomeManager(
            exercise: exercise,
            targetRepsOrSeconds: targetRepsOrSeconds
        ))
    }
    
    private var phaseColor: Color {
        switch manager.phase {
        case .eccentric:
            return Palette.redDeep
        case .isometric:
            return Palette.burgundy
        case .concentric:
            return Palette.redHi
        case .hold:
            return Palette.red
        }
    }
    
    var body: some View {
        ZStack {
            AmbientBackground(
                topSpotOffset: CGSize(width: -100, height: -240),
                bottomSpotOffset: CGSize(width: 100, height: 240)
            )
            
            VStack(spacing: 20) {
                // Barra superior
                HStack {
                    Button {
                        manager.stop()
                        onCancel()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(Palette.paper)
                            .frame(width: 44, height: 44)
                            .background(Palette.surfaceElevated, in: Circle())
                    }
                    .buttonStyle(.plain)
                    
                    Spacer()
                    
                    VStack(spacing: 2) {
                        Text("SERIE \(setNumber) · COACH DE RITMO")
                            .font(.system(size: 11, weight: .bold))
                            .tracking(0.8)
                            .foregroundStyle(Palette.redText)
                        
                        Text(exercise.name)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Palette.paper)
                    }
                    
                    Spacer()
                    
                    // Botón Pausar / Reanudar
                    Button {
                        manager.pauseOrResume()
                    } label: {
                        Image(systemName: manager.isPaused ? "play.fill" : "pause.fill")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Palette.paper)
                            .frame(width: 44, height: 44)
                            .background(Palette.surfaceElevated, in: Circle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 14)
                .padding(.horizontal, 20)
                
                Spacer()
                
                // Disco central de cadencia reactivo
                ZStack {
                    // Halo de luz exterior con blur dinámico
                    Circle()
                        .fill(phaseColor.opacity(0.40))
                        .frame(width: 260, height: 260)
                        .blur(radius: 40)
                    
                    // Anillo exterior
                    Circle()
                        .strokeBorder(Palette.surfaceElevated, lineWidth: 3)
                        .frame(width: 250, height: 250)
                    
                    // Anillo de progreso / pulso
                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [phaseColor, Palette.blush],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 5
                        )
                        .frame(width: 250, height: 250)
                    
                    // Interior Glassmorphism
                    Circle()
                        .fill(.ultraThinMaterial)
                        .frame(width: 236, height: 236)
                        .overlay {
                            Circle()
                                .strokeBorder(Palette.paper.opacity(0.12), lineWidth: 1)
                        }
                    
                    // Información en el centro
                    VStack(spacing: 6) {
                        Text(manager.phase.rawValue.uppercased())
                            .font(.system(size: 13, weight: .bold))
                            .tracking(1.2)
                            .foregroundStyle(Palette.blush)
                        
                        // Cuenta de fase o segundos
                        Text(manager.isTimedExercise ? "\(manager.timedSecondsRemaining)" : "\(manager.phaseSecondsRemaining)")
                            .font(.system(size: 72, weight: .heavy, design: .rounded))
                            .foregroundStyle(Palette.paper)
                            .contentTransition(.numericText())
                        
                        Text(manager.isTimedExercise ? "segundos restantes" : "segundos de fase")
                            .font(.captionText)
                            .foregroundStyle(Palette.textSecondary)
                    }
                }
                .padding(.vertical, 10)
                
                // Subtítulo con instrucción técnica activa
                VStack(spacing: 6) {
                    Text(manager.phase.instructionCue)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Palette.paper)
                    
                    if !manager.isTimedExercise {
                        Text("Repetición \(manager.currentRep) de \(manager.targetRepsOrSeconds) · \(kilosText)")
                            .font(.bodyMedium)
                            .foregroundStyle(Palette.textSecondary)
                    } else {
                        Text("\(targetRepsOrSeconds) segundos de tensión isométrica")
                            .font(.bodyMedium)
                            .foregroundStyle(Palette.textSecondary)
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
                
                // Botones de acción inferiores
                VStack(spacing: 12) {
                    Button {
                        manager.finishEarly()
                    } label: {
                        Text(manager.isTimedExercise ? "Terminar tiempo" : "Hecho · Completar serie")
                    }
                    .buttonStyle(.primaryButton)
                    
                    Button("Cancelar sin guardar") {
                        manager.stop()
                        onCancel()
                        dismiss()
                    }
                    .font(.bodyMedium)
                    .foregroundStyle(Palette.textSecondary)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            manager.onCompleted = { completedReps in
                onComplete(completedReps)
                dismiss()
            }
            manager.start()
        }
        .onDisappear {
            manager.stop()
        }
    }
}

#Preview {
    TempoMetronomeView(
        exercise: WorkoutPlan.mockWeekPlan.days[0].exercises[0],
        setNumber: 1,
        targetRepsOrSeconds: 10,
        kilosText: "16 kg",
        onComplete: { _ in },
        onCancel: {}
    )
}
