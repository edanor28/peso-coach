import SwiftUI

/// Pantalla 6 · Creando tu plan (guia-diseño.md §4 Pantalla 6 y docs/design/06-creando-plan.png).
/// Simula el avance de la IA estructurando la semana según los datos de UserProfile.
struct GeneratingPlanView: View {
    @Environment(\.services) private var services
    
    @State private var progress: Double = 0.2
    @State private var currentStepText: String = "Analizando tu perfil y objetivos..."
    @State private var day2Done: Bool = false
    @State private var day3Done: Bool = false
    @State private var day4Done: Bool = false
    @State private var hasError: Bool = false
    @State private var lastError: AppError? = nil
    @State private var completedDaysAtFailure: Int = 0
    
    var onPlanReady: () -> Void
    
    private var user: UserProfile? {
        services.auth.currentUser
    }
    
    private var daysText: String {
        "\(user?.daysPerWeek ?? 4) días/sem"
    }
    
    private var goalText: String {
        user?.primaryGoal.rawValue ?? "Perder grasa"
    }
    
    private var experienceText: String {
        user?.experienceLevel.rawValue ?? "Intermedio"
    }
    
    private var trainingTitles: [String] {
        let onlyBw = user?.availableEquipment.contains("Solo peso corporal") == true
        if onlyBw {
            return [
                "Piernas y glúteos peso corporal",
                "Empuje y core",
                "Acondicionamiento metabólico",
                "Tracción y espalda funcional",
                "Circuito alta intensidad",
                "Movilidad y resistencia"
            ]
        } else {
            return [
                "Pierna y glúteo",
                "Torso y empuje",
                "Cuerpo completo y fuerza",
                "Tracción y core",
                "Cuerpo completo y acondicionamiento",
                "Torso y brazos"
            ]
        }
    }
    
    var body: some View {
        ZStack {
            AmbientBackground(
                topSpotOffset: CGSize(width: -100, height: -260),
                bottomSpotOffset: CGSize(width: 90, height: 240)
            )
            
            Group {
                if hasError {
                    PlanGenerationErrorView(
                        profile: user,
                        error: lastError,
                        completedDays: completedDaysAtFailure,
                        onRetry: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                hasError = false
                                progress = 0.2
                                currentStepText = "Analizando tu perfil y objetivos..."
                                day2Done = false
                                day3Done = false
                                day4Done = false
                                lastError = nil
                                completedDaysAtFailure = 0
                            }
                            simulatePlanGeneration()
                        },
                        onLater: {
                            onPlanReady()
                        }
                    )
                    .transition(.opacity)
                } else {
                    VStack(alignment: .leading, spacing: 22) {
                        // Etiqueta superior
                        Text("ÚLTIMO PASO")
                            .font(.labelTag)
                            .tracking(1.0)
                            .foregroundStyle(Palette.redText)
                            .padding(.top, 40)
                        
                        // Titular
                        VStack(alignment: .leading, spacing: 6) {
                            SerifHeadline(text: "Armando *tu semana*")
                            
                            Text("Diseñando ejercicios, series y descansos específicos.")
                                .font(.bodyText)
                                .foregroundStyle(Palette.textSecondary)
                        }
                        
                        // Chips con datos reales usados del perfil
                        HStack(spacing: 8) {
                            Chip(text: daysText, style: .redTint)
                            Chip(text: goalText, style: .neutral)
                            Chip(text: experienceText, style: .neutral)
                        }
                        
                        // Tarjeta de cristal: semana en construcción
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("SEMANA EN CONSTRUCCIÓN")
                                    .font(.labelTag)
                                    .tracking(0.8)
                                    .foregroundStyle(Palette.textSecondary)
                                Spacer()
                                Image(systemName: "sparkles")
                                    .font(.system(size: 13))
                                    .foregroundStyle(Palette.redText)
                            }
                            
                            let totalDays = min(6, max(2, user?.daysPerWeek ?? 4))
                            VStack(spacing: 12) {
                                ForEach(0..<totalDays, id: \.self) { idx in
                                    let dayNum = idx + 1
                                    let title = (idx < trainingTitles.count) ? trainingTitles[idx] : "Entrenamiento \(dayNum)"
                                    let state: RowState = (dayNum == 1 || (dayNum == 2 && day2Done) || (dayNum == 3 && day3Done) || (dayNum >= 4 && day4Done)) ? .done : (dayNum == 2 ? (day2Done ? .done : .thinking) : (dayNum == 3 ? (day3Done ? .done : (day2Done ? .thinking : .pending)) : (day4Done ? .done : (day3Done ? .thinking : .pending))))
                                    
                                    dayBuildRow(day: "DÍA \(dayNum)", title: title, state: state)
                                    
                                    if idx < totalDays - 1 {
                                        MatteDivider()
                                    }
                                }
                            }
                        }
                        .glassCard(cornerRadius: 26, padding: 20)
                        
                        // Estado y barra de avance
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 8) {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 14))
                                    .foregroundStyle(Palette.redText)
                                
                                Text(currentStepText)
                                    .font(.bodyMedium)
                                    .foregroundStyle(Palette.paper)
                                    .lineLimit(1)
                            }
                            
                            // Barra de progreso
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule()
                                        .fill(Palette.borderSubtle)
                                        .frame(height: 6)
                                    
                                    Capsule()
                                        .fill(
                                            LinearGradient(
                                                colors: [Palette.redHi, Palette.redDeep],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .frame(width: max(0, min(geo.size.width, geo.size.width * progress)), height: 6)
                                        .animation(.easeInOut(duration: 0.4), value: progress)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 6)
                        }
                        .padding(.top, 4)
                        
                        Spacer()
                        
                        // Pie informativo
                        Text("Si sales de la app, tu plan sigue preparándose.")
                            .font(.captionText)
                            .foregroundStyle(Palette.textTertiary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.bottom, 24)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                }
            }
        }
        .onAppear {
            simulatePlanGeneration()
        }
    }
    
    private enum RowState {
        case done, thinking, pending
    }
    
    private func dayBuildRow(day: String, title: String, state: RowState) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(day)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Palette.textSecondary)
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(state == .pending ? Palette.textTertiary : Palette.paper)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .layoutPriority(1)
            }
            
            Spacer(minLength: 8)
            
            switch state {
            case .done:
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(Palette.redHi)
                    .fixedSize()
            case .thinking:
                HStack(spacing: 4) {
                    Text("Ajustando")
                        .font(.captionText)
                        .foregroundStyle(Palette.redText)
                    ProgressView()
                        .scaleEffect(0.7)
                        .tint(Palette.redText)
                }
                .fixedSize()
            case .pending:
                Text("Pendiente")
                    .font(.captionText)
                    .foregroundStyle(Palette.textTertiary)
                    .fixedSize()
            }
        }
    }
    
    private func simulatePlanGeneration() {
        Task {
            guard let user = services.auth.currentUser else {
                let appError = AppError.unauthenticated
                self.lastError = appError
                withAnimation(.easeInOut(duration: 0.3)) {
                    hasError = true
                }
                return
            }
            
            // Fase 0: Inicial
            progress = 0.25
            currentStepText = "Analizando tu perfil y objetivos..."
            completedDaysAtFailure = 1
            
            // Llamada real de red en paralelo
            async let networkTask = services.plan.regeneratePlan(profile: user)
            
            // Animación de fases visuales concurrente (sin pasar de ~85% hasta que la llamada termine)
            let animationTask = Task { @MainActor in
                try await Task.sleep(nanoseconds: 1_200_000_000)
                progress = 0.50
                currentStepText = "Equilibrando volumen y descansos..."
                day2Done = true
                completedDaysAtFailure = 2
                
                try await Task.sleep(nanoseconds: 1_500_000_000)
                progress = 0.75
                currentStepText = "Añadiendo consejos personalizados del coach..."
                day3Done = true
                completedDaysAtFailure = 3
                
                try await Task.sleep(nanoseconds: 1_500_000_000)
                progress = 0.85
                currentStepText = "Afinando series y cargas..."
            }
            
            do {
                _ = try await networkTask
                do { _ = try await animationTask.value } catch {}
                
                // Completar al 100% cuando la llamada finaliza con éxito
                progress = 1.0
                currentStepText = "¡Tu semana está lista!"
                day4Done = true
                completedDaysAtFailure = 4
                
                try await Task.sleep(nanoseconds: 600_000_000)
                if let uid = services.auth.currentUser?.id {
                    UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding_\(uid)")
                }
                services.auth.hasCompletedOnboarding = true
                onPlanReady()
            } catch {
                animationTask.cancel()
                let appError = AppError.from(error)
                self.lastError = appError
                withAnimation(.easeInOut(duration: 0.3)) {
                    hasError = true
                }
            }
        }
    }
}

#Preview {
    GeneratingPlanView(onPlanReady: {})
}
