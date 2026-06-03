import SwiftUI
import SwiftData
import Charts

struct StatisticsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var records: [DrinkRecord]
    @Query private var profiles: [UserProfile]
    @Query private var achievements: [Achievement]
    
    @State private var selectedPeriod: TimePeriod = .week
    @State private var showingReport = false
    
    private var profile: UserProfile? { profiles.first }
    private var dailyGoal: Double { profile?.dailyGoal ?? 2000 }
    private var streak: Int { DataHelper.currentStreak(records: records, goal: dailyGoal) }
    
    enum TimePeriod: String, CaseIterable {
        case week = "近7天"
        case month = "近30天"
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Period Selector
                    periodSelector
                    
                    // Summary Cards
                    summaryCards
                    
                    // Trend Chart
                    trendChartSection
                    
                    // Drink Type Breakdown
                    drinkBreakdownSection
                    
                    // Calendar View
                    calendarSection
                    
                    // Achievements
                    achievementsSection
                    
                    // Time Distribution
                    timeDistributionSection
                }
                .padding()
            }
            .background(
                LinearGradient(
                    colors: [Color.blue.opacity(0.03), Color.white],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .navigationTitle("📊 数据统计")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showingReport = true }) {
                        Image(systemName: "doc.text")
                            .foregroundColor(.blue)
                    }
                }
            }
            .sheet(isPresented: $showingReport) {
                ReportView(records: records, goal: dailyGoal)
            }
        }
    }
    
    // MARK: - Period Selector
    private var periodSelector: some View {
        HStack(spacing: 0) {
            ForEach(TimePeriod.allCases, id: \.self) { period in
                Button(action: {
                    withAnimation(.spring(response: 0.3)) {
                        selectedPeriod = period
                    }
                }) {
                    Text(period.rawValue)
                        .font(.subheadline)
                        .fontWeight(selectedPeriod == period ? .semibold : .regular)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(selectedPeriod == period ? Color.blue : Color.clear)
                        .foregroundColor(selectedPeriod == period ? .white : .secondary)
                        .cornerRadius(10)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(14)
    }
    
    // MARK: - Summary Cards
    private var summaryCards: some View {
        let days = selectedPeriod == .week ? 7 : 30
        let avg = DataHelper.averageDailyIntake(records: records, days: days)
        let weekData = DataHelper.last7DaysData(records: records)
        let monthData = DataHelper.last30DaysData(records: records)
        let data = selectedPeriod == .week ? weekData : monthData
        let totalIntake = data.reduce(0.0) { $0 + $1.total }
        let completedDays = data.filter { $0.total >= dailyGoal }.count
        
        return LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            SummaryCard(title: "日均饮水", value: "\(Int(avg))ml", icon: "drop.fill", color: .blue)
            SummaryCard(title: "总饮水量", value: formatVolume(totalIntake), icon: "drop.circle.fill", color: .cyan)
            SummaryCard(title: "达标天数", value: "\(completedDays)天", icon: "checkmark.circle.fill", color: .green)
            SummaryCard(title: "连续打卡", value: "\(streak)天", icon: "flame.fill", color: .orange)
        }
    }
    
    private func formatVolume(_ ml: Double) -> String {
        if ml >= 1000 {
            return String(format: "%.1fL", ml / 1000)
        }
        return "\(Int(ml))ml"
    }
    
    // MARK: - Trend Chart
    private var trendChartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("饮水趋势")
                .font(.headline)
            
            let data = selectedPeriod == .week
                ? DataHelper.last7DaysData(records: records)
                : DataHelper.last30DaysData(records: records)
            
            Chart(data, id: \.date) { item in
                BarMark(
                    x: .value("日期", item.date, unit: .day),
                    y: .value("饮水量", item.total)
                )
                .foregroundStyle(
                    item.total >= dailyGoal
                        ? LinearGradient(colors: [.blue, .cyan], startPoint: .bottom, endPoint: .top)
                        : LinearGradient(colors: [.blue.opacity(0.5), .cyan.opacity(0.5)], startPoint: .bottom, endPoint: .top)
                )
                .cornerRadius(4)
                
                // Goal line
                RuleMark(y: .value("目标", dailyGoal))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
                    .foregroundStyle(.red.opacity(0.5))
                    .annotation(position: .top, alignment: .trailing) {
                        Text("目标")
                            .font(.caption2)
                            .foregroundColor(.red.opacity(0.7))
                    }
            }
            .frame(height: 200)
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: selectedPeriod == .week ? 1 : 5)) { _ in
                    AxisGridLine()
                    AxisValueLabel(format: .dateTime.day(), centered: true)
                }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let ml = value.as(Double.self) {
                            Text("\(Int(ml))")
                                .font(.caption2)
                        }
                    }
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(20)
    }
    
    // MARK: - Drink Breakdown
    private var drinkBreakdownSection: some View {
        let days = selectedPeriod == .week ? 7 : 30
        let breakdown = DataHelper.drinkTypeBreakdown(records: records, days: days)
        
        return VStack(alignment: .leading, spacing: 12) {
            Text("饮品分布")
                .font(.headline)
            
            if breakdown.isEmpty {
                HStack {
                    Spacer()
                    Text("暂无数据")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.vertical, 20)
                    Spacer()
                }
            } else {
                // Pie chart
                Chart(breakdown, id: \.type) { item in
                    SectorMark(
                        angle: .value("占比", item.percentage),
                        innerRadius: .ratio(0.6)
                    )
                    .foregroundStyle(item.type.color)
                    .annotation(position: .overlay) {
                        if item.percentage > 0.08 {
                            Text(item.type.icon)
                                .font(.caption)
                        }
                    }
                }
                .frame(height: 180)
                .chartLegend(.hidden)
                
                // Legend
                VStack(spacing: 8) {
                    ForEach(breakdown, id: \.type) { item in
                        HStack(spacing: 10) {
                            Circle()
                                .fill(item.type.color)
                                .frame(width: 10, height: 10)
                            Text(item.type.icon)
                            Text(item.type.displayName)
                                .font(.subheadline)
                            Spacer()
                            Text("\(Int(item.amount))ml")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Text("\(Int(item.percentage * 100))%")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .frame(width: 40, alignment: .trailing)
                        }
                    }
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(20)
    }
    
    // MARK: - Calendar Section
    private var calendarSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("日历视图")
                .font(.headline)
            
            CalendarView(records: records, goal: dailyGoal)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(20)
    }
    
    // MARK: - Achievements Section
    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("成就")
                .font(.headline)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(AchievementType.allCases) { type in
                        let achievement = achievements.first(where: { $0.typeRaw == type.rawValue })
                        AchievementBadge(
                            type: type,
                            isUnlocked: achievement?.isUnlocked ?? false
                        )
                    }
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(20)
    }
    
    // MARK: - Time Distribution
    private var timeDistributionSection: some View {
        let distribution = DataHelper.hourlyDistribution(records: records, days: selectedPeriod == .week ? 7 : 30)
        let maxAmount = distribution.values.max() ?? 1
        
        return VStack(alignment: .leading, spacing: 12) {
            Text("时段分布")
                .font(.headline)
            
            HStack(alignment: .bottom, spacing: 4) {
                ForEach(6..<24, id: \.self) { hour in
                    let amount = distribution[hour] ?? 0
                    let height = maxAmount > 0 ? amount / maxAmount : 0
                    
                    VStack(spacing: 2) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(
                                LinearGradient(
                                    colors: [.blue, .cyan],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .frame(height: CGFloat(height) * 100)
                        
                        Text("\(hour)")
                            .font(.system(size: 8))
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 130)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(20)
    }
}

// MARK: - Summary Card
struct SummaryCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Spacer()
            }
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
    }
}

// MARK: - Calendar View
struct CalendarView: View {
    let records: [DrinkRecord]
    let goal: Double
    @State private var currentMonth = Date()
    
    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)
    private let weekdays = ["日", "一", "二", "三", "四", "五", "六"]
    
    private var monthDays: [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: currentMonth),
              let monthFirstWeekday = calendar.dateComponents([.weekday], from: monthInterval.start).weekday else {
            return []
        }
        
        let daysInMonth = calendar.component(.day, from: calendar.date(byAdding: DateComponents(month: 1, day: -1), to: monthInterval.start)!)
        
        var days: [Date?] = Array(repeating: nil, count: monthFirstWeekday - 1)
        
        for day in 1...daysInMonth {
            if let date = calendar.date(from: DateComponents(year: calendar.component(.year, from: currentMonth), month: calendar.component(.month, from: currentMonth), day: day)) {
                days.append(date)
            }
        }
        
        return days
    }
    
    var body: some View {
        VStack(spacing: 12) {
            // Month Navigation
            HStack {
                Button(action: {
                    withAnimation {
                        currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
                    }
                }) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.blue)
                }
                
                Spacer()
                
                Text(monthTitle)
                    .font(.headline)
                
                Spacer()
                
                Button(action: {
                    withAnimation {
                        currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
                    }
                }) {
                    Image(systemName: "chevron.right")
                        .foregroundColor(.blue)
                }
            }
            
            // Weekday Headers
            HStack {
                ForEach(weekdays, id: \.self) { day in
                    Text(day)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            
            // Calendar Grid
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(monthDays.indices, id: \.self) { index in
                    if let date = monthDays[index] {
                        DayCell(date: date, status: DataHelper.completionStatus(for: date, records: records, goal: goal), isToday: calendar.isDateInToday(date))
                    } else {
                        Color.clear
                            .frame(height: 36)
                    }
                }
            }
            
            // Legend
            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    Circle().fill(.green).frame(width: 8, height: 8)
                    Text("达标")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                HStack(spacing: 4) {
                    Circle().fill(.yellow).frame(width: 8, height: 8)
                    Text("50%+")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                HStack(spacing: 4) {
                    Circle().fill(.red).frame(width: 8, height: 8)
                    Text("低于50%")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年M月"
        return formatter.string(from: currentMonth)
    }
}

struct DayCell: View {
    let date: Date
    let status: DataHelper.CompletionStatus
    let isToday: Bool
    
    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    var body: some View {
        VStack(spacing: 2) {
            Text(dayNumber)
                .font(.caption)
                .fontWeight(isToday ? .bold : .regular)
        }
        .frame(height: 36)
        .frame(maxWidth: .infinity)
        .background(
            Circle()
                .fill(status.color.opacity(isToday ? 0.3 : 0.15))
                .frame(width: 32, height: 32)
        )
        .overlay(
            Circle()
                .stroke(isToday ? Color.blue : Color.clear, lineWidth: 1.5)
                .frame(width: 32, height: 32)
        )
    }
}

// MARK: - Achievement Badge
struct AchievementBadge: View {
    let type: AchievementType
    let isUnlocked: Bool
    
    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(isUnlocked ? Color(hex: type.color).opacity(0.2) : Color.gray.opacity(0.1))
                    .frame(width: 56, height: 56)
                
                Image(systemName: type.icon)
                    .font(.title3)
                    .foregroundColor(isUnlocked ? Color(hex: type.color) : .gray)
                
                if !isUnlocked {
                    Image(systemName: "lock.fill")
                        .font(.caption2)
                        .foregroundColor(.gray)
                        .offset(x: 12, y: 12)
                }
            }
            
            Text(type.rawValue)
                .font(.caption2)
                .fontWeight(.medium)
                .foregroundColor(isUnlocked ? .primary : .secondary)
            
            Text(type.description)
                .font(.system(size: 8))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(width: 70)
        .opacity(isUnlocked ? 1.0 : 0.6)
    }
}