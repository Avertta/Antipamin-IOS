import SwiftUI

struct GoalStepView: View {
    let onNext: () -> Void

    @State private var normBounce: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 32) {
                AnimatedNorm(mood: .judging, size: 2.8)
                    .scaleEffect(normBounce ? 1.05 : 1.0)
                    .animation(.spring(response: 0.4, dampingFraction: 0.5).repeatCount(2, autoreverses: true), value: normBounce)

                VStack(spacing: 12) {
                    Text(String(localized: "step.goal.title"))
                        .font(AppFonts.display(28))
                        .foregroundColor(.shameText)
                        .multilineTextAlignment(.center)

                    Text(String(localized: "step.goal.subtitle"))
                        .font(AppFonts.body())
                        .foregroundColor(.shameSubtext)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                }
            }
            .padding(.horizontal, 24)

            Spacer()

            Button {
                normBounce = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    onNext()
                }
            } label: {
                Text(String(localized: "step.goal.cta"))
            }
            .primaryButton()
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
    }
}
