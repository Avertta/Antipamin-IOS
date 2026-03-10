import SwiftUI

struct SplashView: View {
    let onContinue: () -> Void

    @State private var showFirstLine: Bool = false
    @State private var showPause: Bool = false
    @State private var showSecondLine: Bool = false
    @State private var showButton: Bool = false
    @State private var normMood: NormMood = .idle

    var body: some View {
        ZStack {
            AppColors.gradient.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Norm staring at you
                AnimatedNorm(mood: normMood, size: 2.0)
                    .padding(.bottom, 48)

                VStack(spacing: 16) {
                    if showFirstLine {
                        Text(String(localized: "splash.line1"))
                            .font(AppFonts.display(32))
                            .foregroundColor(.shameText)
                            .multilineTextAlignment(.center)
                            .transition(.asymmetric(
                                insertion: .scale(scale: 0.8).combined(with: .opacity),
                                removal: .opacity
                            ))
                    }

                    if showSecondLine {
                        Text(String(localized: "splash.line2"))
                            .font(AppFonts.body(18))
                            .foregroundColor(.shameSubtext)
                            .multilineTextAlignment(.center)
                            .transition(.asymmetric(
                                insertion: .move(edge: .bottom).combined(with: .opacity),
                                removal: .opacity
                            ))
                    }
                }
                .padding(.horizontal, 32)

                Spacer()

                if showButton {
                    Button(action: onContinue) {
                        Text(String(localized: "splash.cta"))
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
        // Norm stares. 5 seconds of silence.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.spring(response: 0.5)) {
                showFirstLine = true
                normMood = .judging
            }
        }
        // Long pause
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
            withAnimation(.easeIn(duration: 0.6)) {
                showSecondLine = true
                normMood = .disappointed
            }
        }
        // Button appears
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                showButton = true
            }
        }
    }
}
