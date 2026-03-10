import SwiftUI

struct RelationshipStepView: View {
    let draft: ProfileDraft
    let onNext: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(String(localized: "step.relationship.title"))
                        .font(AppFonts.display(30))
                        .foregroundColor(.shameText)
                    Text(String(localized: "step.relationship.subtitle"))
                        .font(AppFonts.caption())
                        .foregroundColor(.shameSubtext)
                }

                VStack(spacing: 10) {
                    ForEach(RelationshipStatus.allCases, id: \.self) { s in
                        SelectionChip(
                            title: s.displayName,
                            isSelected: draft.relationship == s
                        ) {
                            withAnimation(.spring(response: 0.3)) {
                                draft.relationship = s
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)

            Spacer()

            Button {
                guard draft.relationship != nil else { return }
                onNext()
            } label: {
                Text(String(localized: "common.next"))
            }
            .primaryButton()
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
            .opacity(draft.relationship == nil ? 0.5 : 1.0)
            .disabled(draft.relationship == nil)
        }
    }
}
