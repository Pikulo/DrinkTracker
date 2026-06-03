import SwiftUI
import SwiftData

struct ReminderSettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    
    private var profile: UserProfile? { profiles.first }
    
    @State private var reminderEnabled = true
    @State private var reminderStyle = "interval"
    @State private var intervalHours = 2
    @State private var customTimes: [Date] = []
    @State private var quietStart = Calendar.current.date(from: DateComponents(hour: 22, minute: 0))!
    @State private var quietEnd = Calendar.current.date(from: DateComponents(hour: 7, minute: 0))!
    @State private var weekdayEnabled = true
    @State private var weekendEnabled = true
    @State private var reminderMessage = "该喝水啦！💧"
    @State private var selectedSound = "default"
    @State private var showingAddTime = false
    
    private let sounds = [
        ("default", "默认"),
        ("water", "流水声"),
        ("gentle", "轻柔铃声"),
        ("bubble", "气泡声")
    ]
    
    var body: some View {
        NavigationStack {
            Form {
                // Main Toggle
                Section {
                    Toggle("启用提醒", isOn: $reminderEnabled)
                        .tint(.blue)
                } header: {
                    Text("提醒开关")
                } footer: {
                    Text("开启后将在设定时间提醒您喝水")
                }
                
                if reminderEnabled {
                    // Reminder Style
                    Section("提醒模式") {
                        Picker("模式", selection: $reminderStyle) {
                            Text("按时间间隔").tag("interval")
                            Text("自定义时间点").tag("custom")
                        }
                        .pickerStyle(.segmented)
                    }
                    
                    // Interval Settings
                    if reminderStyle == "interval" {
                        Section("提醒间隔") {
                            HStack {
                                Text("每隔")
                                Spacer()
                                Picker("间隔", selection: $intervalHours) {
                                    ForEach([1, 2, 3, 4], id: \.self) { hour in
                                        Text("\(hour) 小时").tag(hour)
                                    }
                                }
                                .pickerStyle(.menu)
                            }
                            
                            Text("从早上 7:00 开始，每隔 \(intervalHours) 小时提醒一次")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    // Custom Time Settings
                    if reminderStyle == "custom" {
                        Section("自定义时间点") {
                            ForEach(customTimes.indices, id: \.self) { index in
                                HStack {
                                    Image(systemName: "clock.fill")
                                        .foregroundColor(.blue)
                                    DatePicker(
                                        "",
                                        selection: Binding(
                                            get: { customTimes[index] },
                                            set: { customTimes[index] = $0 }
                                        ),
                                        displayedComponents: .hourAndMinute
                                    )
                                    .labelsHidden()
                                    
                                    Spacer()
                                    
                                    Button(action: {
                                        customTimes.remove(at: index)
                                    }) {
                                        Image(systemName: "minus.circle.fill")
                                            .foregroundColor(.red)
                                    }
                                }
                            }
                            
                            Button(action: {
                                let newTime = Calendar.current.date(from: DateComponents(hour: 9, minute: 0))!
                                customTimes.append(newTime)
                            }) {
                                HStack {
                                    Image(systemName: "plus.circle.fill")
                                    Text("添加时间点")
                                }
                                .foregroundColor(.blue)
                            }
                        }
                    }
                    
                    // Quiet Time
                    Section("免打扰时段") {
                        DatePicker("开始时间", selection: $quietStart, displayedComponents: .hourAndMinute)
                        DatePicker("结束时间", selection: $quietEnd, displayedComponents: .hourAndMinute)
                        
                        Text("在此时段内不会发送提醒通知")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    // Day Settings
                    Section("重复设置") {
                        Toggle("工作日提醒", isOn: $weekdayEnabled)
                            .tint(.blue)
                        Toggle("周末提醒", isOn: $weekendEnabled)
                            .tint(.blue)
                    }
                    
                    // Message Customization
                    Section("提醒内容") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("提醒标题")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            TextField("输入提醒文字", text: $reminderMessage)
                                .textFieldStyle(.roundedBorder)
                        }
                        
                        // Quick Messages
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                QuickMessageButton(message: "该喝水啦！💧", currentMessage: $reminderMessage)
                                QuickMessageButton(message: "别忘了喝水哦 💙", currentMessage: $reminderMessage)
                                QuickMessageButton(message: "休息一下，喝杯水 🌊", currentMessage: $reminderMessage)
                                QuickMessageButton(message: "保持水分，保持活力 ⚡️", currentMessage: $reminderMessage)
                            }
                        }
                    }
                    
                    // Sound Selection
                    Section("提醒音效") {
                        ForEach(sounds, id: \.0) { sound in
                            HStack {
                                Text(sound.1)
                                Spacer()
                                if selectedSound == sound.0 {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.blue)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedSound = sound.0
                            }
                        }
                    }
                    
                    // Preview
                    Section {
                        Button(action: {
                            NotificationManager.shared.sendTestNotification(message: reminderMessage)
                        }) {
                            HStack {
                                Spacer()
                                Image(systemName: "bell.badge.fill")
                                Text("发送测试通知")
                                    .fontWeight(.medium)
                                Spacer()
                            }
                            .foregroundColor(.blue)
                        }
                    } footer: {
                        Text("点击发送一条测试通知，检查提醒效果")
                    }
                }
            }
            .navigationTitle("🔔 饮水提醒")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                loadSettings()
            }
            .onChange(of: reminderEnabled) { _, _ in saveSettings() }
            .onChange(of: reminderStyle) { _, _ in saveSettings() }
            .onChange(of: intervalHours) { _, _ in saveSettings() }
            .onChange(of: quietStart) { _, _ in saveSettings() }
            .onChange(of: quietEnd) { _, _ in saveSettings() }
            .onChange(of: weekdayEnabled) { _, _ in saveSettings() }
            .onChange(of: weekendEnabled) { _, _ in saveSettings() }
            .onChange(of: reminderMessage) { _, _ in saveSettings() }
            .onChange(of: selectedSound) { _, _ in saveSettings() }
        }
    }
    
    private func loadSettings() {
        guard let p = profile else { return }
        reminderEnabled = p.reminderEnabled
        reminderStyle = p.reminderStyle
        intervalHours = p.reminderIntervalHours
        quietStart = p.quietTimeStart
        quietEnd = p.quietTimeEnd
        weekdayEnabled = p.weekdayReminderEnabled
        weekendEnabled = p.weekendReminderEnabled
        reminderMessage = p.reminderMessage
        selectedSound = p.reminderSound
    }
    
    private func saveSettings() {
        guard let p = profile else { return }
        p.reminderEnabled = reminderEnabled
        p.reminderStyle = reminderStyle
        p.reminderIntervalHours = intervalHours
        p.quietTimeStart = quietStart
        p.quietTimeEnd = quietEnd
        p.weekdayReminderEnabled = weekdayEnabled
        p.weekendReminderEnabled = weekendEnabled
        p.reminderMessage = reminderMessage
        p.reminderSound = selectedSound
        try? modelContext.save()
        
        // Update notifications
        if reminderEnabled {
            scheduleNotifications()
        } else {
            NotificationManager.shared.cancelAllNotifications()
        }
    }
    
    private func scheduleNotifications() {
        NotificationManager.shared.scheduleReminders(
            style: reminderStyle,
            intervalHours: intervalHours,
            customTimes: customTimes,
            quietStart: quietStart,
            quietEnd: quietEnd,
            weekdayEnabled: weekdayEnabled,
            weekendEnabled: weekendEnabled,
            message: reminderMessage
        )
    }
}

struct QuickMessageButton: View {
    let message: String
    @Binding var currentMessage: String
    
    var body: some View {
        Button(action: {
            currentMessage = message
        }) {
            Text(message)
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(16)
                .foregroundColor(.blue)
        }
        .buttonStyle(.plain)
    }
}