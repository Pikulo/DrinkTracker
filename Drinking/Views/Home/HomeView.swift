import SwiftUI
import SwiftData

struct HomeView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @Query private var records: [DrinkRecord]
    @Query private var profiles: [UserProfile]
    @Query private var cups: [CustomCup]
    @Query private var achievements: [Achievement]
    
    @State private var showingDrinkTypeSelector = false
    @State private var showingCustomInput = false
    @State private var selectedDrinkType: DrinkType = .water
    @State private var animateProgress = false
    @State private var waterWaveOffset: CGFloat = 0
    @State private var showAddCup = false
    @State private var editingRecord: DrinkRecord?
    @State private var showDeleteConfirm = false
    @State private var recordToDelete: DrinkRecord?
    
    private var profile: UserProfile? { profiles.first }
    private var dailyGoal: Double { profile?.dailyGoal ?? 2000 }
    private var todayTotal: Double { DataHelper.todayTotal(records: records) }
    private var progress: Double { min(todayTotal / dailyGoal, 1.0) }
    private var percentage: Int { Int(progress * 100) }
    private var remaining: Double { DataHelper.remainingAmount(records: records, goal: dailyGoal) }
    private var streak: Int { DataHelper.currentStreak(records: records, goal: dailyGoal) }
    private var favoriteVolumes: [Int] { DataHelper.topFavoriteVolumes(records: records) }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Progress Ring
                    progressSection
                    
                    // Quick Record Buttons
                    quickRecordSection
                    
                    // Favorite Volumes
                    if !favoriteVolumes.isEmpty {
                        favoriteVolumesSection
                    }
                    
                    // Custom Cups
                    if !cups.isEmpty {
                        customCupsSection
                    }
                    
                    // Today's Records
                    todayRecordsSection
                    
                    // Streak
                    if streak > 0 {
                        streakSection
                    }
                }
                .padding()
            }
            .background(
                LinearGradient(
                    colors: [Color.blue.opacity(0.05), Color.cyan.opacity(0.03), Color.white],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .navigationTitle("💧 喝水记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showingCustomInput = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(.blue)
                    }
                }
            }
            .sheet(isPresented: $showingDrinkTypeSelector) {
                DrinkTypeSelectorView(selectedType: $selectedDrinkType) { type, amount in
                    addRecord(type: type, amount: amount)
                }
            }
            .sheet(isPresented: $showingCustomInput) {
                CustomInputView { type, amount in
                    addRecord(type: type, amount: amount)
                }
            }
            .sheet(isPresented: $showAddCup) {
                AddCupView()
            }
        }
    }
    
    // MARK: - Progress Section
    private var progressSection: some View {
        VStack(spacing: 16) {
            ZStack {
                // Background circle
                Circle()
                    .stroke(Color.blue.opacity(0.1), lineWidth: 20)
                    .frame(width: 220, height: 220)
                
                // Progress circle
                Circle()
                    .trim(from: 0, to: animateProgress ? progress : 0)
                    .stroke(
                        AngularGradient(
                            colors: [.blue, .cyan, .blue],
                            center: .center,
                            startAngle: .degrees(0),
                            endAngle: .degrees(360)
                        ),
                        style: StrokeStyle(lineWidth: 20, lineCap: .round)
                    )
                    .frame(width: 220, height: 220)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1.0), value: animateProgress)
                
                // Water wave animation
                if progress > 0 {
                    WaterWaveView(progress: progress)
                        .frame(width: 190, height: 190)
                        .clipShape(Circle())
                        .opacity(0.3)
                }
                
                // Center content
                VStack(spacing: 4) {
                    Text("\(Int(todayTotal))")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(.blue)
                    
                    Text("/ \(Int(dailyGoal))ml")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text("\(percentage)%")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
            }
            
            // Remaining info
            if remaining > 0 {
                Text("还差 \(Int(remaining))ml，约 \(DataHelper.remainingCups(records: records, goal: dailyGoal)) 杯水")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            } else {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    Text("今日目标已达成！🎉")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.green)
                }
            }
            
            // One-click record button
            Button(action: {
                let defaultVol = profile?.defaultVolume ?? 250
                addRecord(type: .water, amount: defaultVol)
            }) {
                HStack {
                    Image(systemName: "drop.fill")
                        .font(.title3)
                    Text("一键记录 \(Int(profile?.defaultVolume ?? 250))ml")
                        .fontWeight(.semibold)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        colors: [.blue, .cyan],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
                .shadow(color: .blue.opacity(0.3), radius: 8, y: 4)
            }
            .buttonStyle(.plain)
        }
        .padding(24)
        .background(.ultraThinMaterial)
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.05), radius: 10, y: 5)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).delay(0.3)) {
                animateProgress = true
            }
        }
        .onChange(of: todayTotal) { _, _ in
            withAnimation(.easeInOut(duration: 0.5)) {
                animateProgress = true
            }
        }
    }
    
    // MARK: - Quick Record Section
    private var quickRecordSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("快速记录")
                    .font(.headline)
                Spacer()
                Button("更多饮品") {
                    showingDrinkTypeSelector = true
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            
            // Drink type quick buttons
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                ForEach(DrinkType.allCases.prefix(6)) { type in
                    DrinkTypeButton(type: type) {
                        selectedDrinkType = type
                        showingDrinkTypeSelector = true
                    }
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.03), radius: 8, y: 4)
    }
    
    // MARK: - Favorite Volumes Section
    private var favoriteVolumesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("常用容量")
                .font(.headline)
            
            HStack(spacing: 12) {
                ForEach(favoriteVolumes, id: \.self) { volume in
                    Button(action: {
                        addRecord(type: selectedDrinkType, amount: Double(volume))
                    }) {
                        VStack(spacing: 4) {
                            Text("\(volume)")
                                .font(.title3)
                                .fontWeight(.bold)
                            Text("ml")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(12)
                        .foregroundColor(.blue)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.03), radius: 8, y: 4)
    }
    
    // MARK: - Custom Cups Section
    private var customCupsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("我的水杯")
                    .font(.headline)
                Spacer()
                Button(action: { showAddCup = true }) {
                    Image(systemName: "plus.circle")
                        .foregroundColor(.blue)
                }
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(cups.sorted(by: { $0.sortOrder < $1.sortOrder })) { cup in
                        CupButton(cup: cup) {
                            addRecord(type: .water, amount: cup.capacity)
                        }
                    }
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.03), radius: 8, y: 4)
    }
    
    // MARK: - Today's Records Section
    private var todayRecordsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("今日记录")
                .font(.headline)
            
            let todayRecords = DataHelper.todayRecords(from: records).sorted(by: { $0.timestamp > $1.timestamp })
            
            if todayRecords.isEmpty {
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "drop")
                            .font(.largeTitle)
                            .foregroundColor(.blue.opacity(0.3))
                        Text("今天还没有记录哦")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 20)
                    Spacer()
                }
            } else {
                ForEach(todayRecords.prefix(5), id: \.id) { record in
                    RecordRow(record: record, onEdit: {
                        editingRecord = record
                    }, onDelete: {
                        recordToDelete = record
                        showDeleteConfirm = true
                    })
                }
                
                if todayRecords.count > 5 {
                    Text("还有 \(todayRecords.count - 5) 条记录...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.03), radius: 8, y: 4)
        .sheet(item: $editingRecord) { record in
            EditRecordView(record: record) {
                try? modelContext.save()
            }
        }
        .alert("确认删除", isPresented: $showDeleteConfirm) {
            Button("取消", role: .cancel) { }
            Button("删除", role: .destructive) {
                if let record = recordToDelete {
                    modelContext.delete(record)
                    try? modelContext.save()
                }
            }
        } message: {
            if let record = recordToDelete {
                Text("确定要删除这条 \(record.drinkType.displayName) \(Int(record.amount))ml 的记录吗？")
            }
        }
    }
    
    // MARK: - Streak Section
    private var streakSection: some View {
        HStack(spacing: 16) {
            Image(systemName: "flame.fill")
                .font(.title)
                .foregroundColor(.orange)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("连续达标 \(streak) 天")
                    .font(.headline)
                Text("继续保持，加油！💪")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text("🔥")
                .font(.largeTitle)
        }
        .padding()
        .background(
            LinearGradient(
                colors: [.orange.opacity(0.1), .yellow.opacity(0.05)],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .cornerRadius(20)
        .shadow(color: .orange.opacity(0.1), radius: 8, y: 4)
    }
    
    // MARK: - Actions
    private func addRecord(type: DrinkType, amount: Double) {
        let record = DrinkRecord(amount: amount, drinkType: type)
        modelContext.insert(record)
        try? modelContext.save()
        
        // Start undo timer
        appState.startUndoTimer(record: record, modelContext: modelContext)
        
        // Check if goal reached
        let newTotal = todayTotal + amount
        if newTotal >= dailyGoal && todayTotal < dailyGoal {
            withAnimation {
                appState.showCelebration = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                withAnimation {
                    appState.showCelebration = false
                }
            }
        }
        
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
}

// MARK: - Drink Type Button
struct DrinkTypeButton: View {
    let type: DrinkType
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(type.icon)
                    .font(.title)
                Text(type.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
                
                // Health level indicator
                HStack(spacing: 2) {
                    ForEach(0..<type.healthLevel.rawValue, id: \.self) { _ in
                        Circle()
                            .fill(type.healthLevel.color)
                            .frame(width: 4, height: 4)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(type.color.opacity(0.1))
            .cornerRadius(14)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Cup Button
struct CupButton: View {
    let cup: CustomCup
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: cup.icon)
                    .font(.title2)
                    .foregroundColor(Color(hex: cup.colorHex))
                Text(cup.name)
                    .font(.caption)
                    .fontWeight(.medium)
                Text("\(Int(cup.capacity))ml")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .frame(width: 80, height: 80)
            .background(Color(hex: cup.colorHex).opacity(0.1))
            .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Record Row
struct RecordRow: View {
    let record: DrinkRecord
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    private var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: record.timestamp)
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Text(record.drinkType.icon)
                .font(.title3)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(record.drinkType.displayName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(timeString)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text("\(Int(record.amount))ml")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.blue)
            
            // Health level badge
            Circle()
                .fill(record.drinkType.healthLevel.color)
                .frame(width: 8, height: 8)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
        .contentShape(Rectangle())
        .onTapGesture {
            onEdit()
        }
        .contextMenu {
            Button(action: onEdit) {
                Label("编辑", systemImage: "pencil")
            }
            Button(role: .destructive, action: onDelete) {
                Label("删除", systemImage: "trash")
            }
        }
        .swipeActions(edge: .trailing) {
            Button(action: onEdit) {
                Label("编辑", systemImage: "pencil")
            }
            .tint(.blue)
            Button(role: .destructive, action: onDelete) {
                Label("删除", systemImage: "trash")
            }
        }
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}