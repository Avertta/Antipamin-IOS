import SwiftUI

struct NotificationIntensityStepView: View {
    let draft: ProfileDraft
    let onNext: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(String(localized: "step.notifications.title"))
                        .font(AppFonts.display(28))
                        .foregroundColor(.shameText)
                    Text(String(localized: "step.notifications.subtitle"))
                        .font(AppFonts.caption())
                        .foregroundColor(.shameSubtext)
                }

                VStack(spacing: 10) {
                    ForEach(NotificationIntensity.allCases, id: \.self) { intensity in
                        IntensityRow(
                            intensity: intensity,
                            isSelected: draft.notificationIntensity == intensity
                        ) {
                            draft.notificationIntensity = intensity
                        }
                    }
                }

                Text(String(localized: "step.notifications.secret"))
                    .font(AppFonts.fine())
                    .foregroundColor(.shameSubtext.opacity(0.5))
                    .italic()
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 8)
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

struct IntensityRow: View {
    let intensity: NotificationIntensity
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Text(intensity.icon)
                    .font(.system(size: 22))
                VStack(alignment: .leading, spacing: 2) {
                    Text(intensity.displayName)
                        .font(AppFonts.body())
                        .foregroundColor(.shameText)
                    Text(intensity.description)
                        .font(AppFonts.fine())
                        .foregroundColor(.shameSubtext)
                }
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.shamePrimary)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(16)
            .background(isSelected ? Color.shamePrimary.opacity(0.15) : Color.shameCard)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(isSelected ? Color.shamePrimary : Color.clear, lineWidth: 2)
            )
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        }
        .buttonStyle(.plain)
    }
}
