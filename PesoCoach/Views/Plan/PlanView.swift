import SwiftUI

/// Pantalla 3 · Plan (guia-diseño.md §4 Pantalla 3 y docs/design/03-plan.png).
struct PlanView: View {
    @Environment(\.services) private var services
    
    @State private var plan: WorkoutPlan = WorkoutPlan.mockWeekPlan
    @State private var selectedDayId: String = WorkoutPlan.currentDayId()
    @State private var isShowingRegenerateDialog: Bool = false
    
    var onRegeneratePlan: () -> Void
    
    private var selectedDay: DailyWorkout {
        plan.days.first { $0.id == selectedDayId } ?? plan.days[0]
    }
    
    /// Muestra únicamente los días posteriores al seleccionado en la semana
    private var upcomingDays: [DailyWorkout] {
        guard let currentIndex = plan.days.firstIndex(where: { $0.id == selectedDayId }) else {
            return []
        }
        return plan.days.enumerated()
            .filter { $0.offset > currentIndex && $0.element.status != .rest }
            .map { $0.element }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                // Titular de pantalla
                SerifHeadline(text: "Tu *semana*")
                    .padding(.top, 16)
                
                // Tira horizontal de los 7 días
                DayStrip(days: plan.days, selectedDayId: $selectedDayId)
                
                // Tarjeta Hero del día seleccionado
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Chip(text: chipTextFor(selectedDay), style: selectedDay.id == WorkoutPlan.currentDayId() ? .redTint : .neutral)
                        Spacer()
                    }
                    
                    Text(selectedDay.title)
                        .font(.cardHeadline(size: 32))
                        .foregroundStyle(Palette.paper)
                    
                    if !selectedDay.muscleGroups.isEmpty {
                        HStack(spacing: 6) {
                            ForEach(selectedDay.muscleGroups, id: \.self) { muscle in
                                Chip(text: muscle, style: .neutral)
                            }
                        }
                    }
                    
                    // 3 Cifras clave
                    if selectedDay.status != .rest {
                        HStack(spacing: 20) {
                            statItem(number: "\(selectedDay.exercises.count)", label: "ejercicios")
                            statItem(number: "\(selectedDay.targetMinutes)", label: "minutos")
                            statItem(number: "\(selectedDay.targetCalories)", label: "kcal est.")
                        }
                        .padding(.top, 4)
                    } else {
                        Text("Día programado para recuperación muscular y descanso.")
                            .font(.bodyText)
                            .foregroundStyle(Palette.textSecondary)
                    }
                }
                .glassCard(cornerRadius: 28, padding: 22)
                
                // Sección: Próximos entrenamientos (solo días posteriores)
                if !upcomingDays.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("DESPUÉS")
                            .font(.labelTag)
                            .tracking(0.8)
                            .foregroundStyle(Palette.textSecondary)
                        
                        VStack(spacing: 10) {
                            ForEach(upcomingDays) { day in
                                Button {
                                    withAnimation(.easeInOut(duration: 0.18)) {
                                        selectedDayId = day.id
                                    }
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(day.dayOfWeekName)
                                                .font(.labelTag)
                                                .foregroundStyle(Palette.redText)
                                            Text(day.title)
                                                .font(.system(size: 16, weight: .semibold))
                                                .foregroundStyle(Palette.paper)
                                        }
                                        
                                        Spacer()
                                        
                                        HStack(spacing: 8) {
                                            Text("\(day.targetMinutes) min")
                                                .font(.system(size: 14, weight: .medium))
                                                .foregroundStyle(Palette.textSecondary)
                                            Image(systemName: "chevron.right")
                                                .font(.system(size: 13))
                                                .foregroundStyle(Palette.textTertiary)
                                        }
                                    }
                                    .padding(16)
                                    .matteCard(cornerRadius: 18, padding: 0)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                
                // Botón Rehacer la semana con diálogo de confirmación
                Button("Rehacer la semana") {
                    isShowingRegenerateDialog = true
                }
                .buttonStyle(.secondaryButton)
                .padding(.top, 6)
                .confirmationDialog(
                    "¿Rehacer tu semana?",
                    isPresented: $isShowingRegenerateDialog,
                    titleVisibility: .visible
                ) {
                    Button("Generar nueva rutina", role: .destructive) {
                        onRegeneratePlan()
                    }
                    Button("Cancelar", role: .cancel) {}
                } message: {
                    Text("Se diseñará un nuevo plan adaptado a tu perfil y se reiniciará el progreso de los ejercicios de esta semana.")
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
        .onAppear {
            if var current = services.plan.currentPlan {
                current.resetCompletedDaysIfNewWeek()
                services.plan.currentPlan = current
                self.plan = current
                self.selectedDayId = WorkoutPlan.currentDayId()
            } else {
                Task {
                    do {
                        let loaded = try await services.plan.fetchPlan()
                        self.plan = loaded
                        self.selectedDayId = WorkoutPlan.currentDayId()
                    } catch {
                        #if DEBUG
                        print("Error al cargar plan de entrenamiento: \(error.localizedDescription)")
                        #endif
                    }
                }
            }
        }
    }
    
    private func chipTextFor(_ day: DailyWorkout) -> String {
        let isToday = day.id == WorkoutPlan.currentDayId()
        if isToday {
            let totalTrainingDays = plan.days.filter { $0.dayNumberInPlan != nil }.count
            let currentNum = day.dayNumberInPlan ?? 1
            return "HOY · DÍA \(currentNum) DE \(totalTrainingDays)"
        } else if day.status == .rest {
            return "RECUPERACIÓN"
        } else {
            return "\(day.dayOfWeekName.uppercased())"
        }
    }
    
    private func statItem(number: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(number)
                .font(.statNumber(size: 26))
                .foregroundStyle(Palette.paper)
            Text(label)
                .font(.captionText)
                .foregroundStyle(Palette.textSecondary)
        }
    }
}

#Preview {
    ZStack {
        AmbientBackground()
        PlanView(onRegeneratePlan: {})
    }
}
