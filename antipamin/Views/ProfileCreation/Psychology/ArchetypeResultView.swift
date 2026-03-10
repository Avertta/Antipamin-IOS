import SwiftUI

struct ArchetypeResultView: View {
    let draft: ProfileDraft
    let onFinish: () -> Void

    @State private var revealed: Bool = false
    @State private var showConfetti: Bool = false

    var body: some View {
        let archetype = draft.archetype

        ZStack {
            AppColors.gradient.ignoresSafeArea()

            if showConfetti {
                GrayConfettiView()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 24) {
                    Text(archetype.icon)
                        .font(.system(size: 72))
                        .opacity(revealed ? 1 : 0)
                        .scaleEffect(revealed ? 1 : 0.5)
                        .animation(.spring(response: 0.6, dampingFraction: 0.6).delay(0.2), value: revealed)

                    VStack(spacing: 8) {
                        Text(String(localized: "archetype.youare"))
                            .font(AppFonts.caption())
                            .foregroundColor(.shameSubtext)
                            .tracking(2)
                            .opacity(revealed ? 1 : 0)
                            .animation(.easeOut(duration: 0.4).delay(0.4), value: revealed)

                        Text(archetype.name)
                            .font(AppFonts.display(36))
                            .foregroundColor(.shamePrimary)
                            .multilineTextAlignment(.center)
                            .opacity(revealed ? 1 : 0)
                            .offset(y: revealed ? 0 : 20)
                            .animation(.spring(response: 0.5).delay(0.5), value: revealed)

                        Text(archetype.roastText)
                            .font(AppFonts.body())
                            .foregroundColor(.shameSubtext)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                            .opacity(revealed ? 1 : 0)
                            .animation(.easeOut(duration: 0.5).delay(0.7), value: revealed)
                    }
                }

                Spacer()

                Button {
                    onFinish()
                } label: {
                    Text(String(localized: "archetype.cta"))
                }
                .primaryButton()
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
                .opacity(revealed ? 1 : 0)
                .animation(.easeOut(duration: 0.4).delay(1.0), value: revealed)
            }
        }
        .onAppear {
            Task {
                try? await Task.sleep(for: .milliseconds(300))
                revealed = true
                try? await Task.sleep(for: .milliseconds(600))
                showConfetti = true
            }
        }
    }
}
