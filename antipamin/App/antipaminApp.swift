import SwiftUI
import SwiftData
import UserNotifications

@main
struct antipaminApp: App {
    @State private var appState = AppState()
    @State private var inAppTimer: Timer? = nil

    let sharedModelContainer: ModelContainer = {
        let schema = Schema([
            UserProfile.self,
            DailyUsageRecord.self,
            Achievement.self,
            NotificationLogEntry.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(appState)
                .modelContainer(sharedModelContainer)
                .preferredColorScheme(.dark)
                .onAppear {
                    appState.recordAppOpened()
                    startInAppTimer()
                }
                .onDisappear {
                    appState.recordAppClosed()
                    inAppTimer?.invalidate()
                }
        }
    }

    private func startInAppTimer() {
        inAppTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [self] _ in
            Task { @MainActor in
                self.appState.checkInAppUsage()
            }
        }
    }
}
