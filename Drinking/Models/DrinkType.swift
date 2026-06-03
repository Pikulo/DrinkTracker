import SwiftUI
import Foundation

// MARK: - Drink Types
enum DrinkType: String, Codable, CaseIterable, Identifiable {
    case water = "白水"
    case tea = "茶水"
    case coffee = "咖啡"
    case milk = "牛奶/豆浆"
    case juice = "果汁"
    case soda = "碳酸饮料"
    case milkTea = "奶茶"
    case energyDrink = "功能饮料"
    case other = "其他"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .water: return "💧"
        case .tea: return "🍵"
        case .coffee: return "☕️"
        case .milk: return "🥛"
        case .juice: return "🧃"
        case .soda: return "🥤"
        case .milkTea: return "🧋"
        case .energyDrink: return "⚡️"
        case .other: return "🫗"
        }
    }
    
    var healthLevel: HealthLevel {
        switch self {
        case .water: return .level1
        case .tea: return .level2
        case .milk: return .level2
        case .coffee: return .level3
        case .juice: return .level4
        case .milkTea: return .level5
        case .soda: return .level6
        case .energyDrink: return .level6
        case .other: return .level4
        }
    }
    
    var color: Color {
        switch self {
        case .water: return .blue
        case .tea: return .green
        case .coffee: return .brown
        case .milk: return Color(red: 1.0, green: 0.95, blue: 0.85)
        case .juice: return .orange
        case .soda: return .cyan
        case .milkTea: return Color(red: 0.85, green: 0.7, blue: 0.5)
        case .energyDrink: return .yellow
        case .other: return .gray
        }
    }
    
    var displayName: String { rawValue }
}

// MARK: - Health Level (Drinking Pyramid)
enum HealthLevel: Int, Codable, CaseIterable {
    case level1 = 1  // 最健康
    case level2 = 2
    case level3 = 3
    case level4 = 4
    case level5 = 5
    case level6 = 6  // 最不健康
    
    var label: String {
        switch self {
        case .level1: return "最推荐"
        case .level2: return "推荐"
        case .level3: return "适量"
        case .level4: return "注意"
        case .level5: return "少喝"
        case .level6: return "不推荐"
        }
    }
    
    var color: Color {
        switch self {
        case .level1: return .green
        case .level2: return Color(red: 0.4, green: 0.8, blue: 0.3)
        case .level3: return .yellow
        case .level4: return .orange
        case .level5: return Color(red: 1.0, green: 0.4, blue: 0.3)
        case .level6: return .red
        }
    }
    
    var pyramidIcon: String {
        switch self {
        case .level1: return "triangle.fill"
        case .level2: return "triangle.fill"
        case .level3: return "triangle.fill"
        case .level4: return "triangle.fill"
        case .level5: return "triangle.fill"
        case .level6: return "triangle.fill"
        }
    }
}

// MARK: - Tea Subtypes
enum TeaSubtype: String, Codable, CaseIterable, Identifiable {
    case greenTea = "绿茶"
    case blackTea = "红茶"
    case oolongTea = "乌龙茶"
    case whiteTea = "白茶"
    case herbalTea = "花草茶"
    case otherTea = "其他"
    
    var id: String { rawValue }
}

// MARK: - Coffee Subtypes
enum CoffeeSubtype: String, Codable, CaseIterable, Identifiable {
    case americano = "美式"
    case latte = "拿铁"
    case pourOver = "手冲"
    case espresso = "浓缩"
    case cappuccino = "卡布奇诺"
    case mocha = "摩卡"
    case other = "其他"
    
    var id: String { rawValue }
}

// MARK: - Preset Volumes
struct PresetVolume: Identifiable, Hashable {
    let id = UUID()
    let value: Int
    let label: String
    
    static let presets: [PresetVolume] = [
        PresetVolume(value: 100, label: "100ml"),
        PresetVolume(value: 150, label: "150ml"),
        PresetVolume(value: 200, label: "200ml"),
        PresetVolume(value: 250, label: "250ml"),
        PresetVolume(value: 300, label: "300ml"),
        PresetVolume(value: 350, label: "350ml"),
        PresetVolume(value: 400, label: "400ml"),
        PresetVolume(value: 450, label: "450ml"),
        PresetVolume(value: 500, label: "500ml")
    ]
}