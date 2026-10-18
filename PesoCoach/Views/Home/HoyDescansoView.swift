import SwiftUI

/// Pantalla 14 · Día de descanso en Hoy (docs/design/14-hoy-descanso.jpg).
/// Muestra mensaje de recuperación del coach, tira semanal de estado de sesiones
/// y tarjeta del entrenamiento planificado para mañana, con fechas dinámicas.
struct HoyDescansoView: View {
    @Environment(\.services) private var services
    
    var onSeeTomorrowWorkout: (() -> Void)?
    
    private var activePlan: WorkoutPlan {
        services.plan.currentPlan ?? WorkoutPlan.mockWeekPlan
    }
    
    private var userProfile: UserProfile {
        services.auth.currentUser ?? UserProfile.mockEduardo
    }
    
    private var completedSessionsCount: Int {
        activePlan.days.filter { $0.status == .done }.count
    }
    
    private var totalPlannedSessionsCount: Int {
        let trainingDays = activePlan.days.filter { $0.status != .rest }.count
        return trainingDays > 0 ? trainingDays : userProfile.daysPerWeek
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                // Fecha actual dinámica
                Text(formattedDateString())
                    .font(.captionText)
                    .foregroundStyle(Palette.textSecondary)
                    .padding(.top, 16)
                
                // Titular de descanso
                SerifHeadline(text: "Hoy *descansas.*")
                    .padding(.bottom, 2)
                
                // Tarjeta Hero en Cristal
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        // Chip contorno DÍA DE DESCANSO
                        Text("DÍA DE DESCANSO")
                            .font(.system(size: 11, weight: .bold))
                            .tracking(0.8)
                            .foregroundStyle(Palette.blush)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .strokeBorder(Palette.blush.opacity(0.35), lineWidth: 1)
                            )
                        
                        Spacer()
                        
                        Image(systemName: "moon")
                            .font(.system(size: 22, weight: .light))
                            .foregroundStyle(Palette.blush.opacity(0.60))
                    }
                    
                    Text("El músculo crece cuando recuperas. Camina un rato y duerme bien esta noche.")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundStyle(Palette.paper)
                        .lineSpacing(4)
                    
                    // Botón secundario Ver el entreno de mañana
                    Button {
                        onSeeTomorrowWorkout?()
                    } label: {
                        Text("Ver el entreno de mañana")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Palette.paper)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                Capsule()
                                    .fill(Color.white.opacity(0.12))
                                    .overlay(
                                        Capsule()
                                            .strokeBorder(Color.white.opacity(0.18), lineWidth: 1)
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                }
                .glassCard(cornerRadius: 28, padding: 22)
                
                // Sección Esta semana (sesiones dinámicas)
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 6) {
                        Text("Esta semana")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Palette.paper)
                        
                        Text("·  \(completedSessionsCount) de \(totalPlannedSessionsCount) sesiones")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(Palette.textSecondary)
                    }
                    
                    // Tira semanal completa calculada con Calendar.current
                    weekStrip
                        .matteCard(cornerRadius: 22, padding: 14)
                }
                
                // Sección Mañana
                VStack(alignment: .leading, spacing: 12) {
                    Text("Mañana")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Palette.paper)
                    
                    let tomorrow = tomorrowWorkoutData
                    Button {
                        onSeeTomorrowWorkout?()
                    } label: {
                        HStack(spacing: 14) {
                            // Badge día
                            VStack(spacing: 2) {
                                Text(tomorrow.abbr)
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(Palette.textSecondary)
                                Text(tomorrow.num)
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundStyle(Palette.paper)
                            }
                            .frame(width: 46, height: 46)
                            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(tomorrow.title)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(Palette.paper)
                                Text(tomorrow.subtitle)
                                    .font(.captionText)
                                    .foregroundStyle(Palette.textSecondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Palette.textTertiary)
                        }
                    }
                    .buttonStyle(.plain)
                    .matteCard(cornerRadius: 20, padding: 16)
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
    
    // MARK: - Tira semanal dinámica (Calendar.current)
    
    private struct CalendarDayData: Identifiable {
        let id: String
        let letter: String
        let num: String
        let sub: String
        let isDone: Bool
        let isToday: Bool
    }
    
    private var computedWeekDays: [CalendarDayData] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "es_ES")
        calendar.firstWeekday = 2 // Lunes
        
        let today = Date()
        let weekday = calendar.component(.weekday, from: today)
        let daysFromMonday = (weekday + 5) % 7
        let monday = calendar.date(byAdding: .day, value: -daysFromMonday, to: calendar.startOfDay(for: today)) ?? today
        
        let letters = ["L", "M", "MIÉ", "J", "V", "S", "D"]
        let dayIds = ["day_lunes", "day_martes", "day_miercoles", "day_jueves", "day_viernes", "day_sabado", "day_domingo"]
        
        return (0..<7).map { index in
            let date = calendar.date(byAdding: .day, value: index, to: monday) ?? today
            let dayNum = "\(calendar.component(.day, from: date))"
            let isToday = index == daysFromMonday
            let dayId = dayIds[index]
            let dayWorkout = activePlan.days.first(where: { $0.id == dayId })
            let isDone = dayWorkout?.status == .done
            let isRest = dayWorkout?.status == .rest || dayWorkout == nil
            
            let sub: String
            if isToday {
                sub = "hoy"
            } else if isDone {
                sub = "hecho"
            } else if isRest {
                sub = "descanso"
            } else {
                sub = "entreno"
            }
            
            return CalendarDayData(
                id: dayId,
                letter: letters[index],
                num: dayNum,
                sub: sub,
                isDone: isDone,
                isToday: isToday
            )
        }
    }
    
    private var weekStrip: some View {
        HStack(spacing: 0) {
            let days = computedWeekDays
            ForEach(Array(days.enumerated()), id: \.element.id) { index, day in
                dayColumn(letter: day.letter, num: day.num, sub: day.sub, isDone: day.isDone, isToday: day.isToday)
                if index < days.count - 1 {
                    Spacer()
                }
            }
        }
    }
    
    private func dayColumn(letter: String, num: String, sub: String, isDone: Bool, isToday: Bool) -> some View {
        VStack(spacing: 6) {
            Text(letter)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(isToday ? Palette.paper : Palette.textSecondary)
            
            Text(num)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(isDone ? Palette.redText : (isToday ? Palette.paper : Palette.textSecondary))
            
            if isDone {
                VStack(spacing: 2) {
                    Text(sub)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(Palette.redText)
                    Image(systemName: "checkmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Palette.redText)
                }
            } else {
                Text(sub)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(isToday ? Palette.redText : Palette.textTertiary)
            }
        }
        .padding(.vertical, isToday ? 6 : 0)
        .padding(.horizontal, isToday ? 8 : 0)
        .background {
            if isToday {
                Capsule()
                    .strokeBorder(Palette.redDeep.opacity(0.8), lineWidth: 1)
                    .background(Palette.red.opacity(0.12), in: Capsule())
            }
        }
    }
    
    // MARK: - Datos calculados para el día siguiente
    
    private var tomorrowWorkoutData: (abbr: String, num: String, title: String, subtitle: String) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "es_ES")
        let today = Date()
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) ?? today
        let dayNum = "\(calendar.component(.day, from: tomorrow))"
        
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_ES")
        formatter.dateFormat = "EEE"
        let rawAbbr = formatter.string(from: tomorrow).uppercased().replacingOccurrences(of: ".", with: "")
        
        let tomorrowWeekday = calendar.component(.weekday, from: tomorrow)
        let dayId: String
        switch tomorrowWeekday {
        case 2: dayId = "day_lunes"
        case 3: dayId = "day_martes"
        case 4: dayId = "day_miercoles"
        case 5: dayId = "day_jueves"
        case 6: dayId = "day_viernes"
        case 7: dayId = "day_sabado"
        default: dayId = "day_domingo"
        }
        
        if let found = activePlan.days.first(where: { $0.id == dayId }) {
            if found.status == .rest || found.exercises.isEmpty {
                return (rawAbbr, dayNum, "Descanso", "Recuperación activa y descanso")
            } else {
                let exercisesCount = found.exercises.count
                let mins = found.targetMinutes
                let sub = exercisesCount > 0 ? "\(exercisesCount) ejercicios · \(mins) min" : "\(mins) min"
                return (rawAbbr, dayNum, found.title, sub)
            }
        }
        
        return (rawAbbr, dayNum, "Entrenamiento", "Sesión planificada")
    }
    
    private func formattedDateString() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_ES")
        formatter.dateFormat = "EEEE d 'de' MMMM"
        let str = formatter.string(from: Date())
        return str.prefix(1).uppercased() + str.dropFirst()
    }
}

#Preview {
    ZStack {
        AmbientBackground()
        HoyDescansoView()
    }
}
