import SwiftUI
import SwiftData

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    
    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $appState.selectedTab) {
                HomeView()
                    .tabItem {
                        Label("首页", systemImage: "drop.fill")
                    }
                    .tag(0)
                
                StatisticsView()
                    .tabItem {
                        Label("统计", systemImage: "chart.bar.fill")
                    }
                    .tag(1)
                
                ReminderSettingsView()
                    .tabItem {
                        Label("提醒", systemImage: "bell.fill")
                    }
                    .tag(2)
                
                ProfileView()
                    .tabItem {
                        Label("我的", systemImage: "person.fill")
                    }
                    .tag(3)
            }
            .tint(.blue)
            
            // Undo Toast
            if appState.showingUndoToast {
                UndoToastView()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(1)
            }
            
            // Celebration overlay
            if appState.showCelebration {
                CelebrationView()
                    .ignoresSafeArea()
                    .zIndex(2)
                    .allowsHitTesting(false)
            }
        }
        .onAppear {
            if profiles.isEmpty {
                let profile = UserProfile()
                modelContext.insert(profile)
                try? modelContext.save()
            }
        }
    }
}

struct UndoToastView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
            Text("已记录 \(Int(appState.lastRecord?.amount ?? 0))ml")
                .font(.subheadline)
                .fontWeight(.medium)
            
            Spacer()
            
            Button("撤销") {
                appState.undoLastRecord(modelContext: modelContext)
            }
            .fontWeight(.bold)
            .foregroundColor(.blue)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, y: 4)
        .padding(.horizontal)
        .padding(.bottom, 90)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [DrinkRecord.self, UserProfile.self, CustomCup.self, Achievement.self, DailyGoal.self], inMemory: true)
}