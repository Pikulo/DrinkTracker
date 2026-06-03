import SwiftUI
import SwiftData

struct ReportView: View {
    let records: [DrinkRecord]
    let goal: Double
    @Environment(\.dismiss) private var dismiss
    @State private var reportType: ReportType = .weekly
    
    enum ReportType: String, CaseIterable {
        case weekly = "周报"
        case monthly = "月报"
    }
    
    private var weekData: [(date: Date, total: Double)] {
        DataHelper.last7DaysData(records: records)
    }
    
    private var monthData: [(date: Date, total: Double)] {
        DataHelper.last30DaysData(records: records)
    }
    
    private var currentData: [(date: Date, total: Double)] {
        reportType == .weekly ? weekData : monthData
    }
    
    private var averageIntake: Double {
        let days = reportType == .weekly ? 7 : 30
        return DataHelper.averageDailyIntake(records: records, days: days)
    }
    
    private var completedDays: Int {
        currentData.filter { $0.total >= goal }.count
    }
    
    private var totalIntake: Double {
        currentData.reduce(0) { $0 + $1.total }
    }
    
    private var peakHour: Int {
        let days = reportType == .weekly ? 7 : 30
        let distribution = DataHelper.hourlyDistribution(records: records, days: days)
        return distribution.max(by: { $0.value < $1.value })?.key ?? 12
    }
    
    private var lowestHour: Int {
        let days = reportType == .weekly ? 7 : 30
        let distribution = DataHelper.hourlyDistribution(records: records, days: days)
        let nonZero = distribution.filter { $0.value > 0 }
        return nonZero.min(by: { $0.value < $1.value })?.key ?? 22
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Report Type Selector
                    Picker("报告类型", selection: $reportType) {
                        ForEach(ReportType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "doc.text.fill")
                            .font(.largeTitle)
                            .foregroundColor(.blue)
                        Text(reportType == .weekly ? "本周饮水报告" : "本月饮水报告")
                            .font(.title2)
                            .fontWeight(.bold)
                        Text(dateRangeText)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    
                    // Summary
                    reportSummary
                    
                    // Pattern Analysis
                    patternAnalysis
                    
                    // Tips
                    tipsSection
                    
                    // Share Button
                    shareButton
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
            .navigationTitle("报告")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }
    
    private var dateRangeText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日"
        if let first = currentData.first?.date, let last = currentData.last?.date {
            return "\(formatter.string(from: first)) - \(formatter.string(from: last))"
        }
        return ""
    }
    
    private var reportSummary: some View {
        VStack(spacing: 16) {
            // Progress Ring
            ZStack {
                Circle()
                    .stroke(Color.blue.opacity(0.1), lineWidth: 16)
                    .frame(width: 140, height: 140)
                
                Circle()
                    .trim(from: 0, to: min(completedDays > 0 ? Double(completedDays) / Double(currentData.count) : 0, 1.0))
                    .stroke(
                        LinearGradient(colors: [.blue, .cyan], startPoint: .top, endPoint: .bottom),
                        style: StrokeStyle(lineWidth: 16, lineCap: .round)
                    )
                    .frame(width: 140, height: 140)
                    .rotationEffect(.degrees(-90))
                
                VStack(spacing: 2) {
                    Text("\(completedDays)/\(currentData.count)")
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("达标天数")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Stats Grid
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ReportStatItem(title: "总饮水量", value: formatVolume(totalIntake), icon: "drop.fill")
                ReportStatItem(title: "日均饮水", value: "\(Int(averageIntake))ml", icon: "chart.line.uptrend.xyaxis")
                ReportStatItem(title: "达标率", value: "\(completedDays > 0 ? Int(Double(completedDays) / Double(currentData.count) * 100) : 0)%", icon: "percent")
                ReportStatItem(title: "连续达标", value: "\(DataHelper.currentStreak(records: records, goal: goal))天", icon: "flame.fill")
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(20)
    }
    
    private func formatVolume(_ ml: Double) -> String {
        if ml >= 1000 {
            return String(format: "%.1fL", ml / 1000)
        }
        return "\(Int(ml))ml"
    }
    
    private var patternAnalysis: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("饮水规律分析")
                .font(.headline)
            
            VStack(spacing: 12) {
                AnalysisRow(
                    icon: "clock.fill",
                    title: "饮水高峰时段",
                    value: "\(peakHour):00 - \(peakHour + 1):00",
                    color: .blue
                )
                
                AnalysisRow(
                    icon: "moon.fill",
                    title: "饮水最少时段",
                    value: "\(lowestHour):00 - \(lowestHour + 1):00",
                    color: .purple
                )
                
                let breakdown = DataHelper.drinkTypeBreakdown(records: records, days: reportType == .weekly ? 7 : 30)
                if let topDrink = breakdown.first {
                    AnalysisRow(
                        icon: "star.fill",
                        title: "最常饮用",
                        value: "\(topDrink.type.icon) \(topDrink.type.displayName) (\(Int(topDrink.percentage * 100))%)",
                        color: .orange
                    )
                }
                
                if averageIntake < goal {
                    AnalysisRow(
                        icon: "exclamationmark.triangle.fill",
                        title: "建议",
                        value: "日均饮水量未达标，建议增加 \(Int(goal - averageIntake))ml/天",
                        color: .red
                    )
                } else {
                    AnalysisRow(
                        icon: "checkmark.seal.fill",
                        title: "评价",
                        value: "饮水习惯良好，请继续保持！",
                        color: .green
                    )
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(20)
    }
    
    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("💡 健康小贴士")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                TipRow(tip: "起床后喝一杯温水，帮助唤醒身体")
                TipRow(tip: "饭前30分钟喝水有助于消化")
                TipRow(tip: "运动前后及时补充水分")
                TipRow(tip: "避免一次性大量饮水，少量多次最佳")
                TipRow(tip: "睡前1小时减少饮水，避免影响睡眠")
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(20)
    }
    
    private var shareButton: some View {
        Button(action: {
            shareReport()
        }) {
            HStack {
                Image(systemName: "square.and.arrow.up")
                Text("分享报告")
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(colors: [.blue, .cyan], startPoint: .leading, endPoint: .trailing)
            )
            .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }
    
    private func shareReport() {
        let text = """
        💧 饮水\(reportType == .weekly ? "周报" : "月报")
        📅 \(dateRangeText)
        
        总饮水量: \(formatVolume(totalIntake))
        日均饮水: \(Int(averageIntake))ml
        达标天数: \(completedDays)/\(currentData.count)
        达标率: \(completedDays > 0 ? Int(Double(completedDays) / Double(currentData.count) * 100) : 0)%
        
        #喝水记录 #健康生活
        """
        
        let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            var topVC = rootVC
            while let presented = topVC.presentedViewController {
                topVC = presented
            }
            topVC.present(activityVC, animated: true)
        }
    }
}

// MARK: - Report Components
struct ReportStatItem: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.blue)
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.blue.opacity(0.05))
        .cornerRadius(12)
    }
}

struct AnalysisRow: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            Spacer()
        }
    }
}

struct TipRow: View {
    let tip: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "lightbulb.fill")
                .font(.caption)
                .foregroundColor(.yellow)
                .padding(.top, 2)
            Text(tip)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
}