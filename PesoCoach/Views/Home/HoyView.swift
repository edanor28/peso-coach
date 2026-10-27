import SwiftUI

/// Pantalla 2 · Hoy / Daily Briefing KINETIQ.
/// Muestra el saludo inteligente, presencia activa del Coach IA, tarjeta Hero en cristal y lista de ejercicios.
struct HoyView: View {
    @Environment(\.services) private var services
    
    @State private var localWorkout: DailyWorkout?
    
    var onStartWorkout: (DailyWorkout) -> Void
    var onNavigateToPlan: (() -> Void)?
    
    private var currentDailyWorkout: DailyWorkout {
        if let local = localWorkout {
            return local
        }
        let todayId = WorkoutPlan.currentDayId()
        if let plan = services.plan.currentPlan, let found = plan.days.first(where: { $0.id == todayId }) {
            return found
        }
        return WorkoutPlan.mockWeekPlan.todaysWorkout ?? WorkoutPlan.mockWeekPlan.days[0]
    }
    
    private var completedCount: Int {
        if currentDailyWorkout.status == .done {
            return totalCount
        }
        return currentDailyWorkout.exercises.filter(\.isCompleted).count
    }
    
    private var totalCount: Int {
        max(1, currentDailyWorkout.exercises.count)
    }
    
    private var isWorkoutComplete: Bool {
        currentDailyWorkout.status == .done || (completedCount == totalCount && !currentDailyWorkout.exercises.isEmpty)
    }
    
    private var progressRatio: Double {
        Double(completedCount) / Double(totalCount)
    }
    
    private var hasPartialProgress: Bool {
        completedCount > 0 && completedCount < totalCount
    }
    
    private var remainingMinutesText: String {
        if isWorkoutComplete {
            return "¡Entrenamiento completado!"
        } else {
            let perExercise = max(6, currentDailyWorkout.targetMinutes / max(1, totalCount))
            let remaining = currentDailyWorkout.targetMinutes - (completedCount * perExercise)
            return "Te quedan unos \(max(5, remaining)) minutos"
        }
    }
    
    private var headlineText: String {
        let titleLower = currentDailyWorkout.title.lowercased()
        if titleLower.contains("pierna") {
            return "Hoy toca *pierna.*"
        } else if titleLower.contains("torso") || titleLower.contains("empuje") {
            return "Hoy toca *torso.*"
        } else if titleLower.contains("tracción") || titleLower.contains("espalda") {
            return "Hoy toca *tracción.*"
        } else if titleLower.contains("cuerpo completo") || titleLower.contains("acondicionamiento") || titleLower.contains("full body") {
            return "Hoy toca cuerpo *completo.*"
        } else {
            return "Hoy toca *entrenar.*"
        }
    }
    
    var body: some View {
        Group {
            if currentDailyWorkout.status == .rest || currentDailyWorkout.exercises.isEmpty {
                HoyDescansoView(onSeeTomorrowWorkout: onNavigateToPlan)
            } else {
                workoutView
            }
        }
        .onAppear {
            syncWorkoutFromPlan()
        }
    }
    
    private func syncWorkoutFromPlan() {
        if var plan = services.plan.currentPlan {
            plan.resetCompletedDaysIfNewWeek()
            services.plan.currentPlan = plan
            let todayId = WorkoutPlan.currentDayId()
            if let found = plan.days.first(where: { $0.id == todayId }) {
                localWorkout = found
            }
        }
    }
    
    private var workoutView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                // Header superior: Fecha en español + Presencia del Coach IA
                HStack(alignment: .center) {
                    Text(formattedDateString())
                        .font(.captionText)
                        .foregroundStyle(Palette.textSecondary)
                    
                    Spacer()
                    
                    HStack(spacing: 5) {
                        Circle()
                            .fill(Palette.champagne)
                            .frame(width: 5, height: 5)
                        Text("COACH IA • ACTIVO")
                            .font(.system(size: 10, weight: .bold))
                            .tracking(0.8)
                            .foregroundStyle(Palette.champagne)
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background {
                        Capsule()
                            .fill(Palette.chipChampagneBackground)
                    }
                    .overlay {
                        Capsule()
                            .strokeBorder(Palette.chipChampagneBorder, lineWidth: 1)
                    }
                }
                .padding(.top, 16)
                
                // Titular de pantalla dinámico
                SerifHeadline(text: headlineText)
                    .padding(.bottom, 2)
                
                // Tarjeta Hero en Cristal KINETIQ
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 8) {
                        Chip(text: "COACH IA", icon: "sparkles", style: .champagneTint)
                        Chip(text: "\(currentDailyWorkout.targetMinutes) MIN", style: .neutral)
                        if let firstMuscle = currentDailyWorkout.muscleGroups.first {
                            Chip(text: firstMuscle.uppercased(), style: .neutral)
                        }
                        Spacer()
                    }
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text(currentDailyWorkout.title)
                            .font(.cardHeadline(size: 32))
                            .foregroundStyle(Palette.paper)
                        
                        Text(currentDailyWorkout.summary)
                            .font(.bodyText)
                            .foregroundStyle(Palette.textSecondary)
                            .lineSpacing(3)
                        
                        // Micro-tags de grupos musculares si hay más de uno
                        if currentDailyWorkout.muscleGroups.count > 1 {
                            HStack(spacing: 6) {
                                ForEach(currentDailyWorkout.muscleGroups.prefix(3), id: \.self) { group in
                                    Text(group.uppercased())
                                        .font(.system(size: 9, weight: .bold))
                                        .tracking(0.6)
                                        .foregroundStyle(Palette.textSecondary)
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 3)
                                        .background {
                                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                                .fill(Palette.matte)
                                        }
                                        .overlay {
                                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                                .strokeBorder(Palette.borderSubtle, lineWidth: 1)
                                        }
                                }
                            }
                            .padding(.top, 2)
                        }
                    }
                    
                    // Progreso de ejercicios dinámico
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .stroke(Palette.borderSubtle, lineWidth: 4)
                                .frame(width: 38, height: 38)
                            
                            Circle()
                                .trim(from: 0, to: CGFloat(progressRatio))
                                .stroke(Palette.redHi, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                                .frame(width: 38, height: 38)
                                .rotationEffect(.degrees(-90))
                            
                            Text("\(completedCount)/\(totalCount)")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(Palette.paper)
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(completedCount) de \(totalCount) ejercicios completados")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(Palette.paper)
                            Text(remainingMinutesText)
                                .font(.captionText)
                                .foregroundStyle(isWorkoutComplete ? Palette.redText : Palette.textSecondary)
                        }
                    }
                    .padding(.vertical, 4)
                    
                    // Botón primario reactivo al estado
                    Button {
                        onStartWorkout(currentDailyWorkout)
                    } label: {
                        HStack(spacing: 8) {
                            if isWorkoutComplete {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 16))
                                Text("Entrenamiento completado")
                            } else if hasPartialProgress {
                                Text("Continuar entrenamiento")
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 15, weight: .semibold))
                            } else {
                                Text("Empezar entrenamiento")
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 15, weight: .semibold))
                            }
                        }
                    }
                    .buttonStyle(.primaryButton)
                }
                .glassCard(cornerRadius: 28, padding: 22)
                
                // Sección de ejercicios
                VStack(alignment: .leading, spacing: 12) {
                    Text("EJERCICIOS · \(completedCount) DE \(totalCount) HECHO")
                        .font(.labelTag)
                        .tracking(0.8)
                        .foregroundStyle(Palette.textSecondary)
                    
                    VStack(spacing: 0) {
                        ForEach(Array(currentDailyWorkout.exercises.enumerated()), id: \.element.id) { index, exercise in
                            let displayExercise: Exercise = {
                                var ex = exercise
                                if currentDailyWorkout.status == .done {
                                    ex.isCompleted = true
                                }
                                return ex
                            }()
                            ExerciseRow(
                                exercise: displayExercise,
                                onRowTap: {
                                    onStartWorkout(currentDailyWorkout)
                                }
                            )
                            
                            if index < currentDailyWorkout.exercises.count - 1 {
                                MatteDivider()
                            }
                        }
                    }
                    .matteCard(cornerRadius: 22, padding: 14)
                }
                
                // Espaciador inferior mínimo para scroll limpio
                Spacer().frame(height: 20)
            }
            .padding(.horizontal, 20)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            Color.clear
                .frame(height: 12)
                .background {
                    LinearGradient(
                        colors: [
                            Palette.ink.opacity(0.95),
                            Palette.ink.opacity(0.60),
                            Palette.ink.opacity(0.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea(edges: .top)
                }
        }
    }
    
    private func formattedDateString() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_ES")
        formatter.dateFormat = "EEEE, d 'de' MMMM"
        let str = formatter.string(from: Date())
        return str.prefix(1).uppercased() + str.dropFirst()
    }
}

#Preview {
    ZStack {
        AmbientBackground()
        HoyView(onStartWorkout: { _ in })
    }
}
