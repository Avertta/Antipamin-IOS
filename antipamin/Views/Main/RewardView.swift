import SwiftUI
import SwiftData

// The Anti-Reward Reward Screen
// Norm walks to center holding a trophy.
// Looks at trophy. Looks at you. Puts trophy down.
// Your reward is: the knowledge that you did better. That's it.

struct RewardView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context
    @Query private var profiles: [UserProfile]

    @State private var stage: RewardStage = .normEntering
    @State private var normXOffset: CGFloat = -UIScreen.main.bounds.width
    @State private var trophyOpacity: Double = 0
    @State private var textStage: Int = 0
    @State private var normMood: NormMood = .idle

    enum RewardStage {
        case normEntering, holdingTrophy, lookingAtTrophy, lookingAtYou,
             puttingDown, textAppearing, walkingOff, done
    }

    var body: some View {
        ZStack {
            Color.shameBG.opacity(0.96).ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Trophy + Norm stage area
                ZStack {
                    // Trophy
                    if stage != .done {
                        Text("🏆")
                            .font(.system(size: 60))
                            .opacity(trophyOpacity)
                            .offset(y: stage == .puttingDown || stage == .textAppearing ? 40 : -10)
                            .animation(.spring(response: 0.5, dampingFraction: 0.7), value: stage)
                    }

                    // Norm
                    NormView(mood: normMood, scale: 2.0)
                        .frame(width: 160, height: 180)
                        .offset(x: normXOffset, y: 0)
                        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: normXOffset)
                }
                .frame(height: 220)

                // Reward text
                VStack(spacing: 16) {
                    if textStage >= 1 {
                        Text(String(localized: "reward.line1"))
                            .font(AppFonts.headline(20))
                            .foregroundColor(.shameText)
                            .multilineTextAlignment(.center)
                            .transition(.opacity)
                    }
                    if textStage >= 2 {
                        Text(String(localized: "reward.pause"))
                            .font(AppFonts.body())
                            .foregroundColor(.shameSubtext)
                            .italic()
                            .transition(.opacity)
                    }
                    if textStage >= 3 {
                        VStack(spacing: 8) {
                            Text(String(localized: "reward.reveal"))
                                .font(AppFonts.display(28))
                                .foregroundColor(.shameAccent)
                                .multilineTextAlignment(.center)
                                .transition(.scale(scale: 0.8).combined(with: .opacity))

                            Text(String(localized: "reward.punchline"))
                                .font(AppFonts.body(15))
                                .foregroundColor(.shameSubtext)
                                .multilineTextAlignment(.center)
                                .transition(.opacity)
                        }
                    }
                    if textStage >= 4 {
                        Text(String(localized: "reward.gooutside"))
                            .font(AppFonts.display(22))
                            .foregroundColor(.shamePrimary)
                            .multilineTextAlignment(.center)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .padding(.horizontal, 40)
                .animation(.spring(response: 0.5, dampingFraction: 0.8), value: textStage)

                Spacer()

                // Close button (appears at end)
                if textStage >= 4 {
                    Button {
                        dismissReward()
                    } label: {
                        Text(String(localized: "reward.cta"))
                    }
                    .primaryButton()
                    .padding(.horizontal, 24)
                    .padding(.bottom, 48)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .onAppear { runSequence() }
    }

    private func runSequence() {
        // Norm enters from left
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.75)) {
                normXOffset = 0
                stage = .holdingTrophy
            }
            withAnimation(.easeIn(duration: 0.4).delay(0.3)) {
                trophyOpacity = 1.0
            }
        }

        // Norm looks at trophy
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            stage = .lookingAtTrophy
            normMood = .idle
        }

        // Norm looks at you
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            stage = .lookingAtYou
            normMood = .judging
        }

        // Puts trophy down
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
            stage = .puttingDown
            normMood = .disappointed
        }

        // Text begins
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.2) {
            stage = .textAppearing
            withAnimation { textStage = 1 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.2) {
            withAnimation { textStage = 2 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 6.5) {
            withAnimation(.spring(response: 0.5)) { textStage = 3 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 8.0) {
            withAnimation(.spring(response: 0.5)) { textStage = 4 }
        }

        // Norm walks off
        DispatchQueue.main.asyncAfter(deadline: .now() + 8.5) {
            withAnimation(.spring(response: 0.6)) {
                normXOffset = UIScreen.main.bounds.width
                normMood = .walkOff
            }
        }

        // Award invisible badge
        awardBadge()
    }

    private func awardBadge() {
        let earnedSlugs = Set(achievements.map { $0.slug })
        let nextTemplate = Achievement.templates
            .filter { !earnedSlugs.contains($0.slug) && $0.slug.hasPrefix("less-") }
            .first
        if let t = nextTemplate {
            let badge = Achievement(slug: t.slug, title: t.title, subtitle: t.subtitle)
            context.insert(badge)
            try? context.save()
        }
    }

    @Query private var achievements: [Achievement]

    private func dismissReward() {
        withAnimation(.spring(response: 0.4)) {
            appState.showRewardScreen = false
        }
        // Minimize / go to home
        appState.selectedTab = 1
    }
}
