import WidgetKit
import SwiftUI

// MARK: - Timeline Provider
struct DrinkingTimelineProvider: TimelineProvider {
    typealias Entry = DrinkingEntry
    
    func placeholder(in context: Context) -> DrinkingEntry {
        DrinkingEntry(date: Date(), percentage: 60, totalML: 1200, goalML: 2000, recentRecords: [])
    }
    
    func getSnapshot(in context: Context, completion: @escaping (DrinkingEntry) -> Void) {
        let entry = DrinkingEntry(date: Date(), percentage: 60, totalML: 1200, goalML: 2000, recentRecords: [])
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<DrinkingEntry>) -> Void) {
        // In a real app, read from shared UserDefaults or CoreData
        let entry = loadEntry()
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
    
    private func loadEntry() -> DrinkingEntry {
        let defaults = UserDefaults(suiteName: "group.com.drinking.app")
        let total = defaults?.double(forKey: "todayTotal") ?? 0
        let goal = defaults?.double(forKey: "dailyGoal") ?? 2000
        let percentage = goal > 0 ? min(Int(total / goal * 100), 100) : 0
        
        return DrinkingEntry(
            date: Date(),
            percentage: percentage,
            totalML: total,
            goalML: goal,
            recentRecords: []
        )
    }
}

// MARK: - Timeline Entry
struct DrinkingEntry: TimelineEntry {
    let date: Date
    let percentage: Int
    let totalML: Double
    let goalML: Double
    let recentRecords: [WidgetRecord]
    
    var progress: Double {
        goalML > 0 ? min(totalML / goalML, 1.0) : 0
    }
    
    var remaining: Double {
        max(goalML - totalML, 0)
    }
}

struct WidgetRecord {
    let time: String
    let amount: Int
    let type: String
}

// MARK: - Small Widget
struct DrinkingSmallWidget: View {
    let entry: DrinkingEntry
    
    var body: some View {
        ZStack {
            // Background
            ContainerRelativeShape()
                .fill(
                    LinearGradient(
                        colors: [Color.blue.opacity(0.1), Color.cyan.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            VStack(spacing: 8) {
                HStack {
                    Text("💧")
                        .font(.title3)
                    Text("喝水记录")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Spacer()
                }
                
                ZStack {
                    Circle()
                        .stroke(Color.blue.opacity(0.15), lineWidth: 10)
                    
                    Circle()
                        .trim(from: 0, to: entry.progress)
                        .stroke(
                            LinearGradient(colors: [.blue, .cyan], startPoint: .top, endPoint: .bottom),
                            style: StrokeStyle(lineWidth: 10, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                    
                    VStack(spacing: 2) {
                        Text("\(entry.percentage)%")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(.blue)
                        Text("\(Int(entry.totalML))ml")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                    }
                }
                .frame(height: 90)
                
                Text("目标: \(Int(entry.goalML))ml")
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
            }
            .padding()
        }
    }
}

// MARK: - Medium Widget
struct DrinkingMediumWidget: View {
    let entry: DrinkingEntry
    
    var body: some View {
        ZStack {
            ContainerRelativeShape()
                .fill(
                    LinearGradient(
                        colors: [Color.blue.opacity(0.08), Color.cyan.opacity(0.03)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            HStack(spacing: 16) {
                // Progress Ring
                ZStack {
                    Circle()
                        .stroke(Color.blue.opacity(0.15), lineWidth: 12)
                    
                    Circle()
                        .trim(from: 0, to: entry.progress)
                        .stroke(
                            LinearGradient(colors: [.blue, .cyan], startPoint: .top, endPoint: .bottom),
                            style: StrokeStyle(lineWidth: 12, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                    
                    VStack(spacing: 2) {
                        Text("\(entry.percentage)%")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(.blue)
                        Text("\(Int(entry.totalML))ml")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                }
                .frame(width: 100, height: 100)
                
                // Info
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("💧")
                        Text("今日饮水")
                            .font(.headline)
                    }
                    
                    Text("\(Int(entry.totalML))ml / \(Int(entry.goalML))ml")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    if entry.remaining > 0 {
                        Text("还差 \(Int(entry.remaining))ml")
                            .font(.caption)
                            .foregroundColor(.orange)
                    } else {
                        Text("🎉 目标已达成！")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                    
                    // Quick action link
                    Link(destination: URL(string: "drinking://quickadd")!) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("快速记录")
                                .font(.caption)
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.blue)
                        .cornerRadius(16)
                    }
                }
                
                Spacer()
            }
            .padding()
        }
    }
}

// MARK: - Lock Screen Widget
struct DrinkingLockScreenWidget: View {
    let entry: DrinkingEntry
    
    var body: some View {
        ZStack {
            Gauge(value: entry.progress) {
                Image(systemName: "drop.fill")
            } currentValueLabel: {
                Text("\(entry.percentage)%")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
            }
            .gaugeStyle(.accessoryCircular)
            .tint(
                LinearGradient(
                    colors: [.blue, .cyan],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
    }
}

// MARK: - Lock Screen Rectangular Widget
struct DrinkingLockScreenRectangularWidget: View {
    let entry: DrinkingEntry
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "drop.fill")
                .foregroundColor(.blue)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("\(Int(entry.totalML))/\(Int(entry.goalML))ml")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                
                ProgressView(value: entry.progress)
                    .tint(.blue)
            }
            
            Text("\(entry.percentage)%")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(.blue)
        }
    }
}

// MARK: - Widget Configuration
struct DrinkingWidget: Widget {
    let kind: String = "DrinkingWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: DrinkingTimelineProvider()) { entry in
            DrinkingWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("喝水记录")
        .description("查看今日饮水进度")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
    }
}

struct DrinkingWidgetEntryView: View {
    let entry: DrinkingEntry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        switch family {
        case .systemSmall:
            DrinkingSmallWidget(entry: entry)
        case .systemMedium:
            DrinkingMediumWidget(entry: entry)
        case .accessoryCircular:
            DrinkingLockScreenWidget(entry: entry)
        case .accessoryRectangular:
            DrinkingLockScreenRectangularWidget(entry: entry)
        default:
            DrinkingSmallWidget(entry: entry)
        }
    }
}

// MARK: - Widget Bundle
struct DrinkingWidgetBundle: WidgetBundle {
    var body: some Widget {
        DrinkingWidget()
    }
}