import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(AppState.self) private var appState
    @Query private var profiles: [UserProfile]

    var body: some View {
        ZStack {
            Color.shameBG.ignoresSafeArea()

            Group {
                switch resolvedPhase {
                case .onboarding:
                    OnboardingContainerView()
                        .transition(.asymmetric(
                            insertion: .opacity,
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                case .profileCreation:
                    ProfileCreationContainerView()
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                case .main:
                    MainTabView()
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .opacity
                        ))
                }
            }
            .animation(.spring(response: 0.5, dampingFraction: 0.85), value: resolvedPhase)

            // Global toast overlay
            VStack {
                if let message = appState.toastMessage, appState.showToast {
                    NormReactionToast(message: message, isVisible: .constant(true))
                        .padding(.top, 60)
                }
                Spacer()
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: appState.showToast)
            .ignoresSafeArea(edges: .top)

            // In-app usage warning overlay
            if appState.showFiveMinuteWarning {
                FiveMinuteWarningView()
                    .transition(.scale.combined(with: .opacity))
                    .animation(.spring(response: 0.4, dampingFraction: 0.7), value: appState.showFiveMinuteWarning)
                    .zIndex(999)
            }

            // Reward screen
            if appState.showRewardScreen {
                RewardView()
                    .transition(.scale.combined(with: .opacity))
                    .animation(.spring(response: 0.5), value: appState.showRewardScreen)
                    .zIndex(998)
            }
        }
        .onAppear { syncPhase() }
        .onChange(of: profiles.first?.hasCompletedOnboarding) { _, _ in syncPhase() }
        .onChange(of: profiles.first?.hasCompletedProfile) { _, _ in syncPhase() }
    }

    private var resolvedPhase: AppState.AppPhase {
        guard let profile = profiles.first else { return .onboarding }
        if !profile.hasCompletedOnboarding { return .onboarding }
        if !profile.hasCompletedProfile   { return .profileCreation }
        return .main
    }

    private func syncPhase() {
        appState.phase = resolvedPhase
    }
}
