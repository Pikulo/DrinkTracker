import Foundation
import SwiftData
import SwiftUI

// MARK: - Data Helper
class DataHelper {
    static let shared = DataHelper()
    
    // MARK: - Today's Records
    static func todayRecords(from records: [DrinkRecord]) -> [DrinkRecord] {
        let calendar = Calendar.current
        return records.filter { calendar.isDateInToday($0.timestamp) }
    }
    
    static func todayTotal(records: [DrinkRecord]) -> Double {
        todayRecords(from: records).reduce(0) { $0 + $1.amount }
    }
    
    // MARK: - Date-based queries
    static func recordsForDate(_ date: Date, from records: [DrinkRecord]) -> [DrinkRecord] {
        let calendar = Calendar.current
        return records.filter { calendar.isDate($0.timestamp, inSameDayAs: date) }
    }
    
    static func totalForDate(_ date: Date, records: [DrinkRecord]) -> Double {
        recordsForDate(date, from: records).reduce(0) { $0 + $1.amount }
    }
    
    // MARK: - Progress
    static func todayProgress(records: [DrinkRecord], goal: Double) -> Double {
        let total = todayTotal(records: records)
        return min(total / goal, 1.0)
    }
    
    static func todayPercentage(records: [DrinkRecord], goal: Double) -> Int {
        let total = todayTotal(records: records)
        return min(Int(total / goal * 100), 100)
    }
    
    // MARK: - Completion Status
    static func completionStatus(for date: Date, records: [DrinkRecord], goal: Double) -> CompletionStatus {
        let total = totalForDate(date, records: records)
        let percentage = total / goal
        
        if percentage >= 1.0 {
            return .green
        } else if percentage >= 0.5 {
            return .yellow
        } else {
            return .red
        }
    }
    
    enum CompletionStatus {
        case green, yellow, red
        
        var color: Color {
            switch self {
            case .green: return .green
            case .yellow: return .yellow
            case .red: return .red
            }
        }
        
        var emoji: String {
            switch self {
            case .green: return "🟢"
            case .yellow: return "🟡"
            case .red: return "🔴"
            }
        }
    }
    
    // MARK: - Streak
    static func currentStreak(records: [DrinkRecord], goal: Double) -> Int {
        let calendar = Calendar.current
        var streak = 0
        var date = Date()
        
        // Check if today is completed
        let todayTotal = totalForDate(date, records: records)
        if todayTotal >= goal {
            streak = 1
            date = calendar.date(byAdding: .day, value: -1, to: date)!
        } else {
            date = calendar.date(byAdding: .day, value: -1, to: date)!
        }
        
        // Count consecutive days going backwards
        while true {
            let dayTotal = totalForDate(date, records: records)
            if dayTotal >= goal {
                streak += 1
                date = calendar.date(byAdding: .day, value: -1, to: date)!
            } else {
                break
            }
        }
        
        return streak
    }
    
    // MARK: - Weekly/Monthly Data
    static func last7DaysData(records: [DrinkRecord]) -> [(date: Date, total: Double)] {
        let calendar = Calendar.current
        var result: [(date: Date, total: Double)] = []
        
        for i in (0..<7).reversed() {
            guard let date = calendar.date(byAdding: .day, value: -i, to: Date()) else { continue }
            let total = totalForDate(date, records: records)
            result.append((date: date, total: total))
        }
        
        return result
    }
    
    static func last30DaysData(records: [DrinkRecord]) -> [(date: Date, total: Double)] {
        let calendar = Calendar.current
        var result: [(date: Date, total: Double)] = []
        
        for i in (0..<30).reversed() {
            guard let date = calendar.date(byAdding: .day, value: -i, to: Date()) else { continue }
            let total = totalForDate(date, records: records)
            result.append((date: date, total: total))
        }
        
        return result
    }
    
    // MARK: - Drink Type Breakdown
    static func drinkTypeBreakdown(records: [DrinkRecord], days: Int = 7) -> [(type: DrinkType, amount: Double, percentage: Double)] {
        let calendar = Calendar.current
        let startDate = calendar.date(byAdding: .day, value: -days, to: Date())!
        
        let recentRecords = records.filter { $0.timestamp >= startDate }
        let totalAmount = recentRecords.reduce(0.0) { $0 + $1.amount }
        
        guard totalAmount > 0 else { return [] }
        
        var typeAmounts: [DrinkType: Double] = [:]
        for record in recentRecords {
            typeAmounts[record.drinkType, default: 0] += record.amount
        }
        
        return typeAmounts.map { (type: $0.key, amount: $0.value, percentage: $0.value / totalAmount) }
            .sorted { $0.amount > $1.amount }
    }
    
    // MARK: - Time Analysis
    static func hourlyDistribution(records: [DrinkRecord], days: Int = 7) -> [Int: Double] {
        let calendar = Calendar.current
        let startDate = calendar.date(byAdding: .day, value: -days, to: Date())!
        let recentRecords = records.filter { $0.timestamp >= startDate }
        
        var distribution: [Int: Double] = [:]
        for hour in 6..<24 {
            distribution[hour] = 0
        }
        
        for record in recentRecords {
            let hour = calendar.component(.hour, from: record.timestamp)
            distribution[hour, default: 0] += record.amount
        }
        
        return distribution
    }
    
    // MARK: - Average
    static func averageDailyIntake(records: [DrinkRecord], days: Int = 7) -> Double {
        let calendar = Calendar.current
        let startDate = calendar.date(byAdding: .day, value: -days, to: Date())!
        let recentRecords = records.filter { $0.timestamp >= startDate }
        let total = recentRecords.reduce(0.0) { $0 + $1.amount }
        return total / Double(days)
    }
    
    // MARK: - Favorite Volumes
    static func topFavoriteVolumes(records: [DrinkRecord], count: Int = 3) -> [Int] {
        let todayRecords = records.filter {
            Calendar.current.dateComponents([.day], from: $0.timestamp, to: Date()).day ?? 0 <= 30
        }
        
        var volumeCounts: [Int: Int] = [:]
        for record in todayRecords {
            let vol = Int(record.amount)
            volumeCounts[vol, default: 0] += 1
        }
        
        return volumeCounts.sorted { $0.value > $1.value }
            .prefix(count)
            .map { $0.key }
    }
    
    // MARK: - Total Records Count
    static func totalRecordsCount(records: [DrinkRecord]) -> Int {
        records.count
    }
    
    // MARK: - Remaining
    static func remainingAmount(records: [DrinkRecord], goal: Double) -> Double {
        let total = todayTotal(records: records)
        return max(goal - total, 0)
    }
    
    static func remainingCups(records: [DrinkRecord], goal: Double, cupSize: Double = 250) -> Int {
        let remaining = remainingAmount(records: records, goal: goal)
        return Int(ceil(remaining / cupSize))
    }
}