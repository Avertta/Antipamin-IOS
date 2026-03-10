import SwiftUI

struct GenderStepView: View {
    let draft: ProfileDraft
    let onNext: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(String(localized: "step.gender.title"))
                        .font(AppFonts.display(30))
                        .foregroundColor(.shameText)
                    Text(String(localized: "step.gender.subtitle"))
                        .font(AppFonts.caption())
                        .foregroundColor(.shameSubtext)
                }

                VStack(spacing: 12) {
                    ForEach(Gender.allCases, id: \.self) { g in
                        SelectionChip(
                            title: g.displayName,
                            isSelected: draft.gender == g
                        ) {
                            withAnimation(.spring(response: 0.3)) {
                                draft.gender = g
                            }
                        }
                    }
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
    }
}
