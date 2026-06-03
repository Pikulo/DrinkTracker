import Foundation
import UserNotifications

class NotificationManager {
    static let shared = NotificationManager()
    
    private let center = UNUserNotificationCenter.current()
    
    // MARK: - Authorization
    func requestAuthorization() {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permission granted")
            }
        }
    }
    
    // MARK: - Schedule Reminders
    func scheduleReminders(
        style: String,
        intervalHours: Int,
        customTimes: [Date],
        quietStart: Date,
        quietEnd: Date,
        weekdayEnabled: Bool,
        weekendEnabled: Bool,
        message: String
    ) {
        // Cancel existing notifications
        center.removeAllPendingNotificationRequests()
        
        if style == "interval" {
            scheduleIntervalReminders(
                intervalHours: intervalHours,
                quietStart: quietStart,
                quietEnd: quietEnd,
                weekdayEnabled: weekdayEnabled,
                weekendEnabled: weekendEnabled,
                message: message
            )
        } else {
            scheduleCustomTimeReminders(
                times: customTimes,
                weekdayEnabled: weekdayEnabled,
                weekendEnabled: weekendEnabled,
                message: message
            )
        }
    }
    
    // MARK: - Interval Reminders
    private func scheduleIntervalReminders(
        intervalHours: Int,
        quietStart: Date,
        quietEnd: Date,
        weekdayEnabled: Bool,
        weekendEnabled: Bool,
        message: String
    ) {
        let calendar = Calendar.current
        let quietStartHour = calendar.component(.hour, from: quietStart)
        let quietEndHour = calendar.component(.hour, from: quietEnd)
        
        // Generate reminder times from 7:00 to 22:00
        var hour = 7
        while hour <= 22 {
            // Check quiet time
            let isQuietTime: Bool
            if quietStartHour > quietEndHour {
                // Overnight quiet time (e.g., 22:00 - 7:00)
                isQuietTime = hour >= quietStartHour || hour < quietEndHour
            } else {
                isQuietTime = hour >= quietStartHour && hour < quietEndHour
            }
            
            if !isQuietTime {
                let identifier = "drink_reminder_\(hour)"
                
                let content = UNMutableNotificationContent()
                content.title = "喝水提醒"
                content.body = message
                content.sound = .default
                content.badge = 1
                
                var dateComponents = DateComponents()
                dateComponents.hour = hour
                dateComponents.minute = 0
                
                let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
                let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
                
                center.add(request) { error in
                    if let error = error {
                        print("Error scheduling notification: \(error)")
                    }
                }
            }
            
            hour += intervalHours
        }
    }
    
    // MARK: - Custom Time Reminders
    private func scheduleCustomTimeReminders(
        times: [Date],
        weekdayEnabled: Bool,
        weekendEnabled: Bool,
        message: String
    ) {
        let calendar = Calendar.current
        
        for (index, time) in times.enumerated() {
            let identifier = "drink_custom_\(index)"
            
            let content = UNMutableNotificationContent()
            content.title = "喝水提醒"
            content.body = message
            content.sound = .default
            content.badge = 1
            
            var dateComponents = DateComponents()
            dateComponents.hour = calendar.component(.hour, from: time)
            dateComponents.minute = calendar.component(.minute, from: time)
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            
            center.add(request) { error in
                if let error = error {
                    print("Error scheduling notification: \(error)")
                }
            }
        }
    }
    
    // MARK: - Cancel All
    func cancelAllNotifications() {
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
    }
    
    // MARK: - Test Notification
    func sendTestNotification(message: String) {
        let content = UNMutableNotificationContent()
        content.title = "喝水提醒"
        content.body = message
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: "test_notification", content: content, trigger: trigger)
        
        center.add(request) { error in
            if let error = error {
                print("Error sending test notification: \(error)")
            }
        }
    }
    
    // MARK: - Achievement Notification
    func sendAchievementNotification(achievement: String) {
        let content = UNMutableNotificationContent()
        content.title = "🏆 成就解锁！"
        content.body = "恭喜获得「\(achievement)」成就！"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: "achievement_\(achievement)", content: content, trigger: trigger)
        
        center.add(request)
    }
    
    // MARK: - Goal Reached Notification
    func sendGoalReachedNotification() {
        let content = UNMutableNotificationContent()
        content.title = "🎉 目标达成！"
        content.body = "太棒了！今天的饮水目标已经完成！"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: "goal_reached", content: content, trigger: trigger)
        
        center.add(request)
    }
    
    // MARK: - Smart Reminder (Based on History)
    func scheduleSmartReminderBasedOnHistory(records: [DrinkRecord]) {
        let calendar = Calendar.current
        
        // Analyze last 7 days to find low-intake periods
        let startDate = calendar.date(byAdding: .day, value: -7, to: Date())!
        let recentRecords = records.filter { $0.timestamp >= startDate }
        
        var hourlyIntake: [Int: Double] = [:]
        for hour in 6..<23 {
            hourlyIntake[hour] = 0
        }
        
        for record in recentRecords {
            let hour = calendar.component(.hour, from: record.timestamp)
            hourlyIntake[hour, default: 0] += record.amount
        }
        
        // Find hours with lowest intake
        let sortedHours = hourlyIntake.sorted { $0.value < $1.value }
        let lowIntakeHours = sortedHours.prefix(3).map { $0.key }
        
        // Schedule reminders for those hours
        for hour in lowIntakeHours {
            let identifier = "smart_reminder_\(hour)"
            
            let content = UNMutableNotificationContent()
            content.title = "智能提醒 💡"
            content.body = "这个时段您通常喝水较少，别忘了补充水分哦！"
            content.sound = .default
            
            var dateComponents = DateComponents()
            dateComponents.hour = hour
            dateComponents.minute = 0
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            
            center.add(request)
        }
    }
    
    // MARK: - Check Authorization Status
    func checkAuthorizationStatus(completion: @escaping (UNAuthorizationStatus) -> Void) {
        center.getNotificationSettings { settings in
            DispatchQueue.main.async {
                completion(settings.authorizationStatus)
            }
        }
    }
    
    // MARK: - Get Pending Notifications
    func getPendingNotifications(completion: @escaping ([UNNotificationRequest]) -> Void) {
        center.getPendingNotificationRequests { requests in
            DispatchQueue.main.async {
                completion(requests)
            }
        }
    }
}