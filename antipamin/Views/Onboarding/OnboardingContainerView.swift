import SwiftUI
import SwiftData

struct OnboardingContainerView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context
    @Query private var profiles: [UserProfile]

    @State private var step: Int = 0

    var body: some View {
        ZStack {
            AppColors.gradient.ignoresSafeArea()

            switch step {
            case 0:
                SplashView { advance() }
            case 1:
                PrivacyConsentView { advance() }
            case 2:
                LanguageSelectionView(draft: appState.draft) { advance() }
            case 3:
                ScreenTimePermissionView { completeOnboarding() }
            default:
                EmptyView()
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: step)
    }

    private func advance() {
        withAnimation { step += 1 }
    }

    private func completeOnboarding() {
        let profile: UserProfile
        if let existing = profiles.first {
            profile = existing
        } else {
            profile = UserProfile()
            context.insert(profile)
        }
        profile.hasCompletedOnboarding = true
        profile.privacyConsentGiven = true
        try? context.save()
    }
}
