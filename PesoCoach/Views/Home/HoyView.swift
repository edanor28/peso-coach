import SwiftUI

/// Pantalla 2 · Hoy (guia-diseño.md §4 Pantalla 2 y docs/design/02-hoy.png).
struct HoyView: View {
    @Environment(\.services) private var services
    
    @State private var todaysWorkout: DailyWorkout = WorkoutPlan.mockWeekPlan.todaysWorkout ?? WorkoutPlan.mockWeekPlan.days[0]
    
    var onStartWorkout: (DailyWorkout) -> Void
    var onNavigateToPlan: (() -> Void)?
    
    private var completedCount: Int {
        todaysWorkout.exercises.filter(\.isCompleted).count
    }
    
    private var totalCount: Int {
        max(1, todaysWorkout.exercises.count)
    }
    
    private var progressRatio: Double {
        Double(completedCount) / Double(totalCount)
    }
    
    var body: some View {
        Group {
            if todaysWorkout.status == .rest {
                HoyDescansoView(onSeeTomorrowWorkout: onNavigateToPlan)
            } else {
                workoutView
            }
        }
        .onAppear {
            if let activePlan = services.plan.currentPlan, let today = activePlan.todaysWorkout {
                todaysWorkout = today
            }
        }
    }
    
    private var workoutView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                // Fecha
                Text(formattedDateString())
                    .font(.captionText)
                    .foregroundStyle(Palette.textSecondary)
                    .padding(.top, 16)
                
                // Titular de pantalla
                SerifHeadline(text: "Hoy toca *pierna.*")
                    .padding(.bottom, 2)
                
                // Tarjeta Hero en Cristal
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 8) {
                        Chip(text: "TU COACH", icon: "sparkles", style: .redTint)
                        Chip(text: "\(todaysWorkout.targetMinutes) MIN", style: .neutral)
                        Spacer()
                    }
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text(todaysWorkout.title)
                            .font(.cardHeadline(size: 32))
                            .foregroundStyle(Palette.paper)
                        
                        Text(todaysWorkout.summary)
                            .font(.bodyText)
                            .foregroundStyle(Palette.textSecondary)
                            .lineSpacing(3)
                    }
                    
                    // Progreso de ejercicios dinámico
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .stroke(Color.white.opacity(0.12), lineWidth: 4)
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
                            Text("Te quedan unos \(max(5, todaysWorkout.targetMinutes - (completedCount * 8))) minutos")
                                .font(.captionText)
                                .foregroundStyle(Palette.textSecondary)
                        }
                    }
                    .padding(.vertical, 4)
                    
                    // Botón primario
                    Button {
                        onStartWorkout(todaysWorkout)
                    } label: {
                        HStack(spacing: 8) {
                            Text("Empezar entrenamiento")
                            Image(systemName: "arrow.right")
                                .font(.system(size: 15, weight: .semibold))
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
                        ForEach(Array(todaysWorkout.exercises.enumerated()), id: \.element.id) { index, exercise in
                            ExerciseRow(
                                exercise: exercise,
                                onToggleCheck: {
                                    toggleExercise(at: index)
                                }
                            )
                            
                            if index < todaysWorkout.exercises.count - 1 {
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
                .frame(height: 8)
                .background {
                    Rectangle()
                        .fill(.ultraThinMaterial)
                        .overlay {
                            LinearGradient(
                                colors: [
                                    Palette.ink.opacity(0.95),
                                    Palette.ink.opacity(0.50),
                                    Palette.ink.opacity(0.0)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        }
                        .ignoresSafeArea(edges: .top)
                }
        }
    }
    
    private func toggleExercise(at index: Int) {
        todaysWorkout.exercises[index].isCompleted.toggle()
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
