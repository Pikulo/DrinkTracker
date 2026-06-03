import SwiftUI
import SwiftData
import HealthKit

@main
struct DrinkingApp: App {
    @StateObject private var appState = AppState()
    @Environment(\.scenePhase) private var scenePhase
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            DrinkRecord.self,
            UserProfile.self,
            CustomCup.self,
            Achievement.self,
            DailyGoal.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .onAppear {
                    setupApp()
                }
                .onChange(of: scenePhase) { _, newPhase in
                    if newPhase == .active {
                        appState.refreshData()
                    }
                }
        }
        .modelContainer(sharedModelContainer)
    }
    
    private func setupApp() {
        NotificationManager.shared.requestAuthorization()
        HealthKitManager.shared.requestAuthorization { _ in }
    }
}

@MainActor
class AppState: ObservableObject {
    @Published var showingUndoToast = false
    @Published var lastRecord: DrinkRecord?
    @Published var undoTimer: Timer?
    @Published var showCelebration = false
    @Published var selectedTab = 0
    
    func refreshData() {
        // Refresh data when app becomes active
    }
    
    func startUndoTimer(record: DrinkRecord, modelContext: ModelContext) {
        lastRecord = record
        showingUndoToast = true
        
        undoTimer?.invalidate()
        undoTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: false) { [weak self] _ in
            Task { @MainActor in
                self?.showingUndoToast = false
                self?.lastRecord = nil
            }
        }
    }
    
    func undoLastRecord(modelContext: ModelContext) {
        guard let record = lastRecord else { return }
        modelContext.delete(record)
        try? modelContext.save()
        showingUndoToast = false
        lastRecord = nil
        undoTimer?.invalidate()
    }
}