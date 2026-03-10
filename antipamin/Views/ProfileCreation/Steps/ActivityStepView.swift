import SwiftUI

struct ActivityStepView: View {
    let draft: ProfileDraft
    let onNext: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(String(localized: "step.activity.title"))
                        .font(AppFonts.display(30))
                        .foregroundColor(.shameText)
                    Text(String(localized: "step.activity.subtitle"))
                        .font(AppFonts.caption())
                        .foregroundColor(.shameSubtext)
                }

                VStack(spacing: 10) {
                    ForEach(ActivityLevel.allCases, id: \.self) { level in
                        ActivityRow(level: level, isSelected: draft.activity == level) {
                            withAnimation(.spring(response: 0.3)) {
                                draft.activity = level
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)

            Spacer()

            Button {
                guard draft.activity != nil else { return }
                onNext()
            } label: {
                Text(String(localized: "common.next"))
            }
            .primaryButton()
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
            .opacity(draft.activity == nil ? 0.5 : 1.0)
            .disabled(draft.activity == nil)
        }
    }
}

struct ActivityRow: View {
    let level: ActivityLevel
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Text(level.icon)
                    .font(.system(size: 24))
                VStack(alignment: .leading, spacing: 2) {
                    Text(level.displayName)
                        .font(AppFonts.body())
                        .foregroundColor(.shameText)
                    Text(level.sarcasticDescription)
                        .font(AppFonts.fine())
                        .foregroundColor(.shameSubtext)
                }
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.shamePrimary)
                }
            }
            .padding(16)
            .background(isSelected ? Color.shamePrimary.opacity(0.15) : Color.shameCard)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(isSelected ? Color.shamePrimary : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}
