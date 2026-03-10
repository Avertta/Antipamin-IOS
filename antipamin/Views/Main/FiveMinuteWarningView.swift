import SwiftUI

// The 5-Minute Rule: When antipamin has been open 5+ continuous minutes.
// First trigger: modal with Norm arms crossed.
// Second (10min): escalated. Third (15min+): breakdown, app shakes violently.

struct FiveMinuteWarningView: View {
    @Environment(AppState.self) private var appState

    @State private var appShaking: CGFloat = 0
    @State private var shakeTimer: Timer? = nil

    private var triggerCount: Int { appState.fiveMinuteTriggerCount }

    var body: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
                .onTapGesture { /* Block taps behind */ }

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 24) {
                    // Norm's mood escalates
                    AnimatedNorm(mood: normMood, size: 2.0)

                    VStack(spacing: 12) {
                        Text(warningTitle)
                            .font(AppFonts.display(24))
                            .foregroundColor(triggerCount >= 3 ? .shamePrimary : .shameText)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)

                        Text(warningBody)
                            .font(AppFonts.body(15))
                            .foregroundColor(.shameSubtext)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 8)

                    // Buttons
                    VStack(spacing: 10) {
                        Button {
                            dismissAndClose()
                        } label: {
                            Text(String(localized: "warning.cta.close"))
                        }
                        .primaryButton()

                        // The "5 more minutes" grayed button
                        Button {
                            // Tapping shows Norm react — doesn't do anything
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.3)) {
                                appShaking = 8
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                withAnimation { appShaking = 0 }
                            }
                        } label: {
                            Text(String(localized: "warning.cta.five_more"))
                                .font(AppFonts.body())
                                .foregroundColor(.shameSubtext.opacity(0.4))
                                .frame(maxWidth: .infinity)
                                .frame(height: 48)
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color.shameCard.opacity(0.5))
                        )
                        .overlay(
                            Text(String(localized: "warning.cta.dont_dare"))
                                .font(AppFonts.fine())
                                .foregroundColor(.shamePrimary.opacity(0.7))
                                .offset(y: 4)
                                .opacity(appShaking > 0 ? 1 : 0)
                                .animation(.easeOut(duration: 0.3), value: appShaking)
                        )
                    }
                }
                .padding(28)
                .background(Color.shameCard)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .shadow(color: .black.opacity(0.6), radius: 24, x: 0, y: -8)
                .offset(x: appShaking)
                .animation(.spring(response: 0.1, dampingFraction: 0.2), value: appShaking)
            }
            .padding(.horizontal, 16)
        }
        .onAppear {
            if triggerCount >= 3 { startShakeLoop() }
        }
        .onDisappear { shakeTimer?.invalidate() }
    }

    private var normMood: NormMood {
        switch triggerCount {
        case 1:  return .judging
        case 2:  return .horrified
        default: return .breakdown
        }
    }

    private var warningTitle: String {
        switch triggerCount {
        case 1:  return String(localized: "warning.5min.title")
        case 2:  return String(localized: "warning.10min.title")
        default: return String(localized: "warning.15min.title")
        }
    }

    private var warningBody: String {
        switch triggerCount {
        case 1:  return String(localized: "warning.5min.body")
        case 2:  return String(localized: "warning.10min.body")
        default: return String(localized: "warning.15min.body")
        }
    }

    private func startShakeLoop() {
        shakeTimer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { _ in
            withAnimation(.spring(response: 0.08, dampingFraction: 0.2)) {
                appShaking = CGFloat.random(in: -6...6)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation { appShaking = 0 }
            }
        }
    }

    private func dismissAndClose() {
        shakeTimer?.invalidate()
        withAnimation(.spring(response: 0.4)) {
            appState.showFiveMinuteWarning = false
        }
        // Suggest going to home
        appState.selectedTab = 1

        // Send notification to reinforce leaving
        NotificationService.shared.sendInAppWarning(
            triggerCount: triggerCount,
            username: ""
        )
    }
}
