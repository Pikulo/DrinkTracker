import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @Query private var cups: [CustomCup]
    @Query private var records: [DrinkRecord]
    @Query private var achievements: [Achievement]
    
    @State private var showingGoalEditor = false
    @State private var showingCupManager = false
    @State private var showingHealthSettings = false
    @State private var showingAbout = false
    @State private var showingPrivacyPolicy = false
    @State private var showingExport = false
    
    private var profile: UserProfile? { profiles.first }
    private var totalRecords: Int { records.count }
    private var streak: Int { DataHelper.currentStreak(records: records, goal: profile?.dailyGoal ?? 2000) }
    private var unlockedAchievements: Int { achievements.filter { $0.isUnlocked }.count }
    
    var body: some View {
        NavigationStack {
            List {
                // Profile Header
                Section {
                    HStack(spacing: 16) {
                        // Avatar
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [.blue, .cyan],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 70, height: 70)
                            
                            Image(systemName: "person.fill")
                                .font(.title)
                                .foregroundColor(.white)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(profile?.name.isEmpty == true ? "饮水达人" : (profile?.name ?? "饮水达人"))
                                .font(.title3)
                                .fontWeight(.bold)
                            
                            Text("累计记录 \(totalRecords) 杯")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 8)
                    .onTapGesture {
                        showingGoalEditor = true
                    }
                }
                
                // Stats Quick View
                Section {
                    HStack(spacing: 0) {
                        StatQuickView(title: "连续打卡", value: "\(streak)天", icon: "flame.fill", color: .orange)
                        Divider().frame(height: 40)
                        StatQuickView(title: "成就", value: "\(unlockedAchievements)", icon: "trophy.fill", color: .yellow)
                        Divider().frame(height: 40)
                        StatQuickView(title: "水杯", value: "\(cups.count)", icon: "cup.and.saucer.fill", color: .blue)
                    }
                    .frame(maxWidth: .infinity)
                }
                
                // Goal Settings
                Section("目标设置") {
                    HStack {
                        Image(systemName: "target")
                            .foregroundColor(.blue)
                            .frame(width: 24)
                        Text("每日饮水目标")
                        Spacer()
                        Text("\(Int(profile?.dailyGoal ?? 2000))ml")
                            .foregroundColor(.secondary)
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { showingGoalEditor = true }
                    
                    HStack {
                        Image(systemName: "drop.fill")
                            .foregroundColor(.cyan)
                            .frame(width: 24)
                        Text("默认记录容量")
                        Spacer()
                        Text("\(Int(profile?.defaultVolume ?? 250))ml")
                            .foregroundColor(.secondary)
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { showingGoalEditor = true }
                    
                    HStack {
                        Image(systemName: "figure.run")
                            .foregroundColor(.green)
                            .frame(width: 24)
                        Text("运动日调整")
                        Spacer()
                        Text("+\(Int(profile?.exerciseAdjustment ?? 500))ml")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Image(systemName: "thermometer.sun.fill")
                            .foregroundColor(.orange)
                            .frame(width: 24)
                        Text("炎热天气调整")
                        Spacer()
                        Text("+\(Int(profile?.weatherAdjustment ?? 300))ml")
                            .foregroundColor(.secondary)
                    }
                }
                
                // Health Integration
                Section("健康数据") {
                    HStack {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.red)
                            .frame(width: 24)
                        Toggle("Apple Health 同步", isOn: Binding(
                            get: { profile?.healthSyncEnabled ?? false },
                            set: { profile?.healthSyncEnabled = $0; try? modelContext.save() }
                        ))
                        .tint(.red)
                    }
                    
                    HStack {
                        Image(systemName: "icloud.fill")
                            .foregroundColor(.blue)
                            .frame(width: 24)
                        Toggle("iCloud 同步", isOn: Binding(
                            get: { profile?.iCloudSyncEnabled ?? true },
                            set: { profile?.iCloudSyncEnabled = $0; try? modelContext.save() }
                        ))
                        .tint(.blue)
                    }
                }
                
                // Personal Info
                Section("个人信息") {
                    HStack {
                        Image(systemName: "person.text.rectangle")
                            .foregroundColor(.purple)
                            .frame(width: 24)
                        Text("年龄")
                        Spacer()
                        Text("\(profile?.age ?? 25) 岁")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Image(systemName: "figure.stand")
                            .foregroundColor(.indigo)
                            .frame(width: 24)
                        Text("性别")
                        Spacer()
                        Text(profile?.gender.rawValue ?? "未设置")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Image(systemName: "scalemass.fill")
                            .foregroundColor(.teal)
                            .frame(width: 24)
                        Text("体重")
                        Spacer()
                        Text(String(format: "%.1f kg", profile?.weight ?? 60))
                            .foregroundColor(.secondary)
                    }
                    
                    if !(profile?.useCustomGoal ?? false) {
                        HStack {
                            Image(systemName: "calculator")
                                .foregroundColor(.gray)
                                .frame(width: 24)
                            Text("推荐饮水量")
                            Spacer()
                            Text("\(Int(profile?.recommendedGoal ?? 1800))ml")
                                .foregroundColor(.blue)
                        }
                    }
                }
                
                // Water Cups
                Section("我的水杯") {
                    ForEach(cups.sorted(by: { $0.sortOrder < $1.sortOrder })) { cup in
                        HStack(spacing: 12) {
                            Image(systemName: cup.icon)
                                .font(.title3)
                                .foregroundColor(Color(hex: cup.colorHex))
                                .frame(width: 24)
                            VStack(alignment: .leading) {
                                Text(cup.name)
                                    .font(.subheadline)
                                Text("\(Int(cup.capacity))ml")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                        }
                    }
                    .onDelete { indexSet in
                        let sorted = cups.sorted(by: { $0.sortOrder < $1.sortOrder })
                        for index in indexSet {
                            modelContext.delete(sorted[index])
                        }
                        try? modelContext.save()
                    }
                    
                    Button(action: { showingCupManager = true }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("添加水杯")
                        }
                        .foregroundColor(.blue)
                    }
                }
                
                // Achievements
                Section("成就") {
                    let allAchievements = AchievementType.allCases
                    ForEach(allAchievements) { type in
                        let achievement = achievements.first(where: { $0.typeRaw == type.rawValue })
                        HStack(spacing: 12) {
                            Image(systemName: type.icon)
                                .font(.title3)
                                .foregroundColor(achievement?.isUnlocked == true ? Color(hex: type.color) : .gray)
                                .frame(width: 24)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(type.rawValue)
                                    .font(.subheadline)
                                Text(type.description)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            if achievement?.isUnlocked == true {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundColor(Color(hex: type.color))
                            } else {
                                Image(systemName: "lock.fill")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                }
                
                // Data Management
                Section("数据管理") {
                    Button(action: { showingExport = true }) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                                .foregroundColor(.blue)
                                .frame(width: 24)
                            Text("导出数据")
                                .foregroundColor(.primary)
                        }
                    }
                    
                    Button(action: {
                        // Backup to iCloud
                    }) {
                        HStack {
                            Image(systemName: "icloud.and.arrow.up")
                                .foregroundColor(.blue)
                                .frame(width: 24)
                            Text("备份到 iCloud")
                                .foregroundColor(.primary)
                        }
                    }
                    
                    Button(action: {
                        // Restore from iCloud
                    }) {
                        HStack {
                            Image(systemName: "icloud.and.arrow.down")
                                .foregroundColor(.blue)
                                .frame(width: 24)
                            Text("从 iCloud 恢复")
                                .foregroundColor(.primary)
                        }
                    }
                    
                    Button(role: .destructive, action: {
                        clearAllData()
                    }) {
                        HStack {
                            Image(systemName: "trash")
                                .frame(width: 24)
                            Text("清除所有数据")
                        }
                    }
                }
                
                // About
                Section("关于") {
                    HStack {
                        Text("版本")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    Button(action: { showingPrivacyPolicy = true }) {
                        HStack {
                            Text("隐私政策")
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Button(action: { showingAbout = true }) {
                        HStack {
                            Text("关于应用")
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("👤 个人中心")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingGoalEditor) {
                GoalEditorView(profile: profile)
            }
            .sheet(isPresented: $showingCupManager) {
                AddCupView()
            }
            .sheet(isPresented: $showingPrivacyPolicy) {
                PrivacyPolicyView()
            }
            .sheet(isPresented: $showingAbout) {
                AboutView()
            }
        }
    }
    
    private func clearAllData() {
        for record in records { modelContext.delete(record) }
        for cup in cups { modelContext.delete(cup) }
        for achievement in achievements { modelContext.delete(achievement) }
        try? modelContext.save()
    }
}

// MARK: - Stat Quick View
struct StatQuickView: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Goal Editor View
struct GoalEditorView: View {
    let profile: UserProfile?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var name: String = ""
    @State private var age: Int = 25
    @State private var weight: String = ""
    @State private var dailyGoal: String = ""
    @State private var defaultVolume: String = ""
    @State private var selectedGender: Gender = .unspecified
    @State private var useCustomGoal = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section("个人信息") {
                    TextField("昵称", text: $name)
                    
                    Picker("性别", selection: $selectedGender) {
                        ForEach(Gender.allCases, id: \.self) { gender in
                            Text(gender.rawValue).tag(gender)
                        }
                    }
                    
                    HStack {
                        Text("年龄")
                        Spacer()
                        TextField("25", value: $age, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Text("岁")
                    }
                    
                    HStack {
                        Text("体重")
                        Spacer()
                        TextField("60.0", text: $weight)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Text("kg")
                    }
                }
                
                Section("饮水目标") {
                    Toggle("自定义目标", isOn: $useCustomGoal)
                        .tint(.blue)
                    
                    if !useCustomGoal {
                        let w = Double(weight) ?? 60
                        let recommended = max(500, min(5000, w * 30))
                        
                        HStack {
                            Text("推荐目标")
                            Spacer()
                            Text("\(Int(recommended))ml")
                                .foregroundColor(.blue)
                        }
                    }
                    
                    HStack {
                        Text("每日目标")
                        Spacer()
                        TextField("2000", text: $dailyGoal)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Text("ml")
                    }
                }
                
                Section("默认容量") {
                    HStack {
                        Text("一键记录容量")
                        Spacer()
                        TextField("250", text: $defaultVolume)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Text("ml")
                    }
                }
                
                Section {
                    Button(action: {
                        if !useCustomGoal {
                            let w = Double(weight) ?? 60
                            let recommended = max(500, min(5000, w * 30))
                            profile?.dailyGoal = recommended
                        }
                    }) {
                        Text("使用推荐目标")
                            .frame(maxWidth: .infinity)
                            .foregroundColor(.blue)
                    }
                }
            }
            .navigationTitle("编辑个人信息")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("保存") { save() }
                }
            }
            .onAppear {
                guard let p = profile else { return }
                name = p.name
                age = p.age
                weight = String(format: "%.1f", p.weight)
                dailyGoal = "\(Int(p.dailyGoal))"
                defaultVolume = "\(Int(p.defaultVolume))"
                selectedGender = p.gender
                useCustomGoal = p.useCustomGoal
            }
        }
    }
    
    private func save() {
        guard let p = profile else { return }
        p.name = name
        p.age = age
        p.weight = Double(weight) ?? 60
        p.dailyGoal = Double(dailyGoal) ?? 2000
        p.defaultVolume = Double(defaultVolume) ?? 250
        p.genderRaw = selectedGender.rawValue
        p.useCustomGoal = useCustomGoal
        try? modelContext.save()
        dismiss()
    }
}

// MARK: - Privacy Policy View
struct PrivacyPolicyView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("隐私政策")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("最后更新：2024年1月1日")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Group {
                        SectionHeader(title: "数据收集")
                        Text("本应用不会收集任何个人身份信息。所有饮水记录数据均存储在您的设备本地，我们不会上传、传输或与第三方共享您的数据。")
                        
                        SectionHeader(title: "Apple Health 数据")
                        Text("如果您选择开启 Apple Health 同步，本应用将读取您的体重、性别等基本信息，用于计算个性化的饮水推荐量。同时，您的饮水记录将写入 Apple Health。这些数据仅在您的设备上处理，不会上传至我们的服务器。")
                        
                        SectionHeader(title: "iCloud 同步")
                        Text("如果您选择开启 iCloud 同步功能，您的数据将通过 Apple 的 iCloud 服务在您的多个设备间同步。数据传输和存储均由 Apple 管理，受 Apple 隐私政策保护。")
                        
                        SectionHeader(title: "本地通知")
                        Text("本应用使用本地通知功能提醒您按时喝水。通知由系统在本地生成，不涉及网络通信。")
                        
                        SectionHeader(title: "数据删除")
                        Text("您可以在应用内随时删除所有数据。卸载应用也会自动清除所有本地存储的数据。")
                        
                        SectionHeader(title: "儿童隐私")
                        Text("本应用不针对13岁以下儿童，也不会有意收集儿童的个人信息。")
                        
                        SectionHeader(title: "政策更新")
                        Text("我们可能会不时更新本隐私政策。更新后的政策将在应用内发布。")
                        
                        SectionHeader(title: "联系我们")
                        Text("如果您对本隐私政策有任何疑问，请通过应用内的反馈功能联系我们。")
                    }
                }
                .padding()
            }
            .navigationTitle("隐私政策")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }
}

struct SectionHeader: View {
    let title: String
    var body: some View {
        Text(title)
            .font(.headline)
            .padding(.top, 8)
    }
}

// MARK: - About View
struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    
    static var appIcon: UIImage {
        guard let icons = Bundle.main.infoDictionary?["CFBundleIcons"] as? [String: Any],
              let primaryIcon = icons["CFBundlePrimaryIcon"] as? [String: Any],
              let iconFiles = primaryIcon["CFBundleIconFiles"] as? [String],
              let lastIcon = iconFiles.last,
              let image = UIImage(named: lastIcon)
        else {
            return UIImage()
        }
        return image
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()
                
                VStack(spacing: 12) {
                    Image(uiImage: Self.appIcon)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 100, height: 100)
                        .clipShape(RoundedRectangle(cornerRadius: 22))
                        .shadow(color: .black.opacity(0.1), radius: 8, y: 4)
                    
                    Text("喝水记录")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("版本 1.0.0")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                VStack(spacing: 12) {
                    Text("简单、智能的饮水记录助手")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    Text("帮助您养成健康的饮水习惯")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                VStack(spacing: 8) {
                    FeatureRow(icon: "drop.fill", text: "一键记录饮水")
                    FeatureRow(icon: "chart.bar.fill", text: "详细数据统计")
                    FeatureRow(icon: "bell.fill", text: "智能饮水提醒")
                    FeatureRow(icon: "trophy.fill", text: "成就激励系统")
                    FeatureRow(icon: "heart.fill", text: "Apple Health 集成")
                }
                .padding(.horizontal, 40)
                
                Spacer()
                
                Text("Made with ❤️ and SwiftUI")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .navigationTitle("关于")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 24)
            Text(text)
                .font(.subheadline)
            Spacer()
        }
    }
}