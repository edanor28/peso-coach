import SwiftUI

/// Pantalla 14 · Día de descanso en Hoy (docs/design/14-hoy-descanso.jpg).
/// Muestra mensaje de recuperación del coach, tira semanal de estado de sesiones
/// y tarjeta del entrenamiento planificado para mañana.
struct HoyDescansoView: View {
    var onSeeTomorrowWorkout: (() -> Void)?
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                // Fecha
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
                
                // Sección Esta semana
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 6) {
                        Text("Esta semana")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Palette.paper)
                        
                        Text("·  2 de 4 sesiones")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(Palette.textSecondary)
                    }
                    
                    // Tira semanal completa (7 días)
                    weekStrip
                        .matteCard(cornerRadius: 22, padding: 14)
                }
                
                // Sección Mañana
                VStack(alignment: .leading, spacing: 12) {
                    Text("Mañana")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Palette.paper)
                    
                    Button {
                        onSeeTomorrowWorkout?()
                    } label: {
                        HStack(spacing: 14) {
                            // Badge día
                            VStack(spacing: 2) {
                                Text("JUE")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(Palette.textSecondary)
                                Text("15")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundStyle(Palette.paper)
                            }
                            .frame(width: 46, height: 46)
                            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Empuje y hombro")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(Palette.paper)
                                Text("4 ejercicios · 40 min")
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
    
    // Tira semanal idéntica a docs/design/14-hoy-descanso.jpg
    private var weekStrip: some View {
        HStack(spacing: 0) {
            dayColumn(letter: "L", num: "12", sub: "hecho", isDone: true, isToday: false)
            Spacer()
            dayColumn(letter: "M", num: "13", sub: "hecho", isDone: true, isToday: false)
            Spacer()
            dayColumn(letter: "MIÉ", num: "14", sub: "hoy", isDone: false, isToday: true)
            Spacer()
            dayColumn(letter: "J", num: "15", sub: "entreno", isDone: false, isToday: false)
            Spacer()
            dayColumn(letter: "V", num: "16", sub: "entreno", isDone: false, isToday: false)
            Spacer()
            dayColumn(letter: "S", num: "17", sub: "descanso", isDone: false, isToday: false)
            Spacer()
            dayColumn(letter: "D", num: "18", sub: "descanso", isDone: false, isToday: false)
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

