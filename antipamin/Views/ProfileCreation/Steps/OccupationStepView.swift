import SwiftUI

struct OccupationStepView: View {
    let draft: ProfileDraft
    let onNext: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(String(localized: "step.occupation.title"))
                        .font(AppFonts.display(30))
                        .foregroundColor(.shameText)
                    Text(String(localized: "step.occupation.subtitle"))
                        .font(AppFonts.caption())
                        .foregroundColor(.shameSubtext)
                }

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 10) {
                        ForEach(Occupation.allCases, id: \.self) { occ in
                            SelectionChip(
                                title: occ.displayName,
                                isSelected: draft.occupation == occ
                            ) {
                                withAnimation(.spring(response: 0.3)) {
                                    draft.occupation = occ
                                }
                            }
                        }
                    }
                    .padding(.bottom, 16)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)

            Button {
                guard draft.occupation != nil else { return }
                onNext()
            } label: {
                Text(String(localized: "common.next"))
            }
            .primaryButton()
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
            .opacity(draft.occupation == nil ? 0.5 : 1.0)
            .disabled(draft.occupation == nil)
        }
    }
}
