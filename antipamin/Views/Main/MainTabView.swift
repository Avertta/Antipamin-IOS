import SwiftUI

struct MainTabView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var state = appState
        TabView(selection: $state.selectedTab) {
            StatsView()
                .tabItem {
                    Label(String(localized: "tab.stats"), systemImage: "chart.bar.fill")
                }
                .tag(0)

            HomeView()
                .tabItem {
                    Label(String(localized: "tab.home"), systemImage: "house.fill")
                }
                .tag(1)

            NotificationsLogView()
                .tabItem {
                    Label(String(localized: "tab.notifications"), systemImage: "bell.fill")
                }
                .tag(2)

            ProfileView()
                .tabItem {
                    Label(String(localized: "tab.profile"), systemImage: "person.fill")
                }
                .tag(3)
        }
        .tint(.shamePrimary)
    }
}
