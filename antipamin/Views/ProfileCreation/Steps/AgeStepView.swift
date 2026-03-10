import SwiftUI

struct AgeStepView: View {
    let draft: ProfileDraft
    let onNext: () -> Void

    @State private var localAge: Double = 25
    @State private var reactionText: String = ""

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(String(localized: "step.age.title"))
                        .font(AppFonts.display(30))
                        .foregroundColor(.shameText)
                    Text(String(localized: "step.age.subtitle"))
                        .font(AppFonts.caption())
                        .foregroundColor(.shameSubtext)
                }

                Text("\(Int(localAge))")
                    .font(AppFonts.display(80))
                    .foregroundColor(.shamePrimary)
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.3), value: Int(localAge))
                    .frame(maxWidth: .infinity)

                Slider(value: $localAge, in: 13...90, step: 1)
                    .tint(.shamePrimary)
                    .onChange(of: localAge) { _, v in
                        draft.age = Int(v)
                        updateReaction(Int(v))
                    }

                HStack {
                    Text("13").font(AppFonts.fine()).foregroundColor(.shameSubtext)
                    Spacer()
                    Text("90").font(AppFonts.fine()).foregroundColor(.shameSubtext)
                }

                if !reactionText.isEmpty {
                    Text(reactionText)
                        .font(AppFonts.body(15))
                        .foregroundColor(.shameSubtext)
                        .italic()
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.shameCard)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .transition(.scale(scale: 0.9).combined(with: .opacity))
                        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: reactionText)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)

            Spacer()

            Button(action: onNext) {
                Text(String(localized: "common.next"))
            }
            .primaryButton()
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
        .onAppear {
            localAge = Double(draft.age > 0 ? draft.age : 25)
            updateReaction(Int(localAge))
        }
    }

    private func updateReaction(_ age: Int) {
        let text: String
        switch age {
        case ..<18:  text = "Put the phone down and go touch grass. Immediately."
        case 18...25: text = "Peak years. Wasted."
        case 26...35: text = "Ah. The quarter-life crisis demographic."
        case 36...50: text = "You know better. That's what makes this sad."
        default:      text = "Sir/Ma'am. Please."
        }
        withAnimation { reactionText = text }
    }
}
