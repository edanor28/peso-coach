import Foundation
import UserNotifications
import Observation

/// Protocolo del servicio de notificaciones locales (guia-diseño.md §5 y Punto 3).
@MainActor
protocol NotificationServiceProtocol: AnyObject {
    var isAuthorized: Bool { get }
    var dailyReminderEnabled: Bool { get }
    
    func requestAuthorization() async -> Bool
    func checkAuthorizationStatus() async -> Bool
    func scheduleRestTimerNotification(seconds: Int, nextExerciseName: String?)
    func cancelRestTimerNotification()
    func scheduleDailyWorkoutReminder(hour: Int, minute: Int)
    func cancelDailyWorkoutReminder()
    func setDailyReminderEnabled(_ enabled: Bool)
}

extension NotificationServiceProtocol {
    func scheduleDailyWorkoutReminder() {
        scheduleDailyWorkoutReminder(hour: 9, minute: 0)
    }
}

/// Implementación real de notificaciones locales para iOS (iOS 17+).
@MainActor
@Observable
final class NotificationService: NotificationServiceProtocol {
    var isAuthorized: Bool = false
    var dailyReminderEnabled: Bool = false
    
    private let center = UNUserNotificationCenter.current()
    private let restNotificationId = "pesocoach_rest_timer_notification"
    private let dailyReminderId = "pesocoach_daily_workout_reminder"
    
    init() {
        self.dailyReminderEnabled = UserDefaults.standard.bool(forKey: "pesocoach_daily_reminder_enabled")
        Task {
            _ = await checkAuthorizationStatus()
        }
    }
    
    func checkAuthorizationStatus() async -> Bool {
        let settings = await center.notificationSettings()
        let authorized = (settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional)
        self.isAuthorized = authorized
        return authorized
    }
    
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            self.isAuthorized = granted
            return granted
        } catch {
            self.isAuthorized = false
            return false
        }
    }
    
    func scheduleRestTimerNotification(seconds: Int, nextExerciseName: String?) {
        guard seconds > 0 else { return }
        cancelRestTimerNotification()
        
        let content = UNMutableNotificationContent()
        content.title = "¡Descanso terminado!"
        if let next = nextExerciseName, !next.isEmpty {
            content.body = "Toca comenzar la siguiente serie de \(next)."
        } else {
            content.body = "Es momento de comenzar la siguiente serie."
        }
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(max(1, seconds)), repeats: false)
        let request = UNNotificationRequest(identifier: restNotificationId, content: content, trigger: trigger)
        
        center.add(request) { error in
            if let error = error {
                #if DEBUG
                print("Error al programar notificación de descanso: \(error.localizedDescription)")
                #endif
            }
        }
    }
    
    func cancelRestTimerNotification() {
        center.removePendingNotificationRequests(withIdentifiers: [restNotificationId])
    }
    
    func scheduleDailyWorkoutReminder(hour: Int = 9, minute: Int = 0) {
        cancelDailyWorkoutReminder()
        
        let content = UNMutableNotificationContent()
        content.title = "Hora de entrenar con PesoCoach"
        content.body = "Tu plan de hoy está listo. Dedica unos minutos para avanzar hacia tu objetivo."
        content.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: dailyReminderId, content: content, trigger: trigger)
        
        center.add(request) { error in
            if let error = error {
                #if DEBUG
                print("Error al programar recordatorio diario: \(error.localizedDescription)")
                #endif
            }
        }
    }
    
    func cancelDailyWorkoutReminder() {
        center.removePendingNotificationRequests(withIdentifiers: [dailyReminderId])
    }
    
    func setDailyReminderEnabled(_ enabled: Bool) {
        self.dailyReminderEnabled = enabled
        UserDefaults.standard.set(enabled, forKey: "pesocoach_daily_reminder_enabled")
        if enabled {
            scheduleDailyWorkoutReminder()
        } else {
            cancelDailyWorkoutReminder()
        }
    }
}

/// Implementación Mock para pruebas unitarias y SwiftUI Previews.
@MainActor
@Observable
final class MockNotificationService: NotificationServiceProtocol {
    var isAuthorized: Bool = true
    var dailyReminderEnabled: Bool = false
    var lastScheduledRestSeconds: Int?
    var lastNextExerciseName: String?
    
    init(isAuthorized: Bool = true, dailyReminderEnabled: Bool = false) {
        self.isAuthorized = isAuthorized
        self.dailyReminderEnabled = dailyReminderEnabled
    }
    
    func requestAuthorization() async -> Bool {
        self.isAuthorized = true
        return true
    }
    
    func checkAuthorizationStatus() async -> Bool {
        return isAuthorized
    }
    
    func scheduleRestTimerNotification(seconds: Int, nextExerciseName: String?) {
        self.lastScheduledRestSeconds = seconds
        self.lastNextExerciseName = nextExerciseName
    }
    
    func cancelRestTimerNotification() {
        self.lastScheduledRestSeconds = nil
        self.lastNextExerciseName = nil
    }
    
    func scheduleDailyWorkoutReminder(hour: Int, minute: Int) {
        self.dailyReminderEnabled = true
    }
    
    func cancelDailyWorkoutReminder() {
        self.dailyReminderEnabled = false
    }
    
    func setDailyReminderEnabled(_ enabled: Bool) {
        self.dailyReminderEnabled = enabled
    }
}
