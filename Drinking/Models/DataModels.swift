import Foundation
import SwiftData

// MARK: - Drink Record
@Model
final class DrinkRecord {
    var id: UUID
    var amount: Double // ml
    var drinkTypeRaw: String
    var subtype: String?
    var note: String?
    var timestamp: Date
    var caffeineAmount: Double? // mg
    
    var drinkType: DrinkType {
        get { DrinkType(rawValue: drinkTypeRaw) ?? .water }
        set { drinkTypeRaw = newValue.rawValue }
    }
    
    init(amount: Double, drinkType: DrinkType, subtype: String? = nil, note: String? = nil, timestamp: Date = Date(), caffeineAmount: Double? = nil) {
        self.id = UUID()
        self.amount = amount
        self.drinkTypeRaw = drinkType.rawValue
        self.subtype = subtype
        self.note = note
        self.timestamp = timestamp
        self.caffeineAmount = caffeineAmount
    }
}

// MARK: - User Profile
@Model
final class UserProfile {
    var id: UUID
    var name: String
    var age: Int
    var genderRaw: String
    var weight: Double // kg
    var dailyGoal: Double // ml
    var defaultVolume: Double // ml
    var useCustomGoal: Bool
    var healthSyncEnabled: Bool
    var iCloudSyncEnabled: Bool
    var exerciseAdjustment: Double // ml added on exercise days
    var weatherAdjustment: Double // ml added on hot days
    var reminderIntervalHours: Int
    var reminderEnabled: Bool
    var quietTimeStart: Date
    var quietTimeEnd: Date
    var weekendReminderEnabled: Bool
    var weekdayReminderEnabled: Bool
    var reminderStyle: String
    var reminderSound: String
    var reminderMessage: String
    var createdAt: Date
    var favoriteVolumnes: [Int]
    
    var gender: Gender {
        get { Gender(rawValue: genderRaw) ?? .unspecified }
        set { genderRaw = newValue.rawValue }
    }
    
    var recommendedGoal: Double {
        let base = weight * 30
        return max(500, min(5000, base))
    }
    
    init() {
        self.id = UUID()
        self.name = ""
        self.age = 25
        self.genderRaw = Gender.unspecified.rawValue
        self.weight = 60.0
        self.dailyGoal = 2000
        self.defaultVolume = 250
        self.useCustomGoal = false
        self.healthSyncEnabled = false
        self.iCloudSyncEnabled = true
        self.exerciseAdjustment = 500
        self.weatherAdjustment = 300
        self.reminderIntervalHours = 2
        self.reminderEnabled = true
        self.quietTimeStart = Calendar.current.date(from: DateComponents(hour: 22, minute: 0)) ?? Date()
        self.quietTimeEnd = Calendar.current.date(from: DateComponents(hour: 7, minute: 0)) ?? Date()
        self.weekendReminderEnabled = true
        self.weekdayReminderEnabled = true
        self.reminderStyle = "interval"
        self.reminderSound = "default"
        self.reminderMessage = "该喝水啦！💧"
        self.createdAt = Date()
        self.favoriteVolumnes = []
    }
}

enum Gender: String, Codable, CaseIterable {
    case male = "男"
    case female = "女"
    case unspecified = "未设置"
}

// MARK: - Custom Cup
@Model
final class CustomCup {
    var id: UUID
    var name: String
    var capacity: Double // ml
    var icon: String
    var colorHex: String
    var sortOrder: Int
    
    init(name: String, capacity: Double, icon: String = "cup.and.saucer.fill", colorHex: String = "#007AFF", sortOrder: Int = 0) {
        self.id = UUID()
        self.name = name
        self.capacity = capacity
        self.icon = icon
        self.colorHex = colorHex
        self.sortOrder = sortOrder
    }
}

// MARK: - Achievement
@Model
final class Achievement {
    var id: UUID
    var typeRaw: String
    var unlockedDate: Date?
    var isUnlocked: Bool
    
    var type: AchievementType {
        get { AchievementType(rawValue: typeRaw) ?? .weeklyChampion }
        set { typeRaw = newValue.rawValue }
    }
    
    init(type: AchievementType) {
        self.id = UUID()
        self.typeRaw = type.rawValue
        self.unlockedDate = nil
        self.isUnlocked = false
    }
    
    func unlock() {
        isUnlocked = true
        unlockedDate = Date()
    }
}

enum AchievementType: String, Codable, CaseIterable, Identifiable {
    case weeklyChampion = "一周达人"
    case monthlyKing = "补水王者"
    case hundredCups = "百杯勇士"
    case thousandCups = "千杯不醉"
    case firstRecord = "启程之饮"
    case perfectDay = "完美一天"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .weeklyChampion: return "star.circle.fill"
        case .monthlyKing: return "crown.fill"
        case .hundredCups: return "figure.run.circle.fill"
        case .thousandCups: return "trophy.fill"
        case .firstRecord: return "drop.circle.fill"
        case .perfectDay: return "checkmark.seal.fill"
        }
    }
    
    var color: String {
        switch self {
        case .weeklyChampion: return "#FFD700"
        case .monthlyKing: return "#FF6B35"
        case .hundredCups: return "#4CAF50"
        case .thousandCups: return "#9C27B0"
        case .firstRecord: return "#2196F3"
        case .perfectDay: return "#E91E63"
        }
    }
    
    var description: String {
        switch self {
        case .weeklyChampion: return "连续7天达标"
        case .monthlyKing: return "连续30天达标"
        case .hundredCups: return "累计记录100杯"
        case .thousandCups: return "累计记录1000杯"
        case .firstRecord: return "完成第一次记录"
        case .perfectDay: return "一天内完成目标"
        }
    }
    
    var requirement: Int {
        switch self {
        case .weeklyChampion: return 7
        case .monthlyKing: return 30
        case .hundredCups: return 100
        case .thousandCups: return 1000
        case .firstRecord: return 1
        case .perfectDay: return 1
        }
    }
}

// MARK: - Daily Goal
@Model
final class DailyGoal {
    var id: UUID
    var date: Date
    var targetAmount: Double
    var isExerciseDay: Bool
    var isHotWeather: Bool
    
    init(date: Date = Date(), targetAmount: Double = 2000, isExerciseDay: Bool = false, isHotWeather: Bool = false) {
        self.id = UUID()
        self.date = date
        self.targetAmount = targetAmount
        self.isExerciseDay = isExerciseDay
        self.isHotWeather = isHotWeather
    }
}