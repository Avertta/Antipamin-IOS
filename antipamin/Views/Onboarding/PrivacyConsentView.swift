import SwiftUI

struct PrivacyConsentView: View {
    let onContinue: () -> Void

    @State private var consentToggle: Bool = false
    @State private var showContent: Bool = false
    @State private var shakeTrigger: Bool = false

    var body: some View {
        ZStack {
            AppColors.gradient.ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 28) {
                        // Header
                        VStack(alignment: .leading, spacing: 8) {
                            Text(String(localized: "privacy.title"))
                                .font(AppFonts.display(36))
                                .foregroundColor(.shameText)
                                .lineLimit(2)
                                .minimumScaleFactor(0.7)

                            Text(String(localized: "privacy.subtitle"))
                                .font(AppFonts.caption())
                                .foregroundColor(.shameSubtext)
                        }

                        // Privacy cards
                        PrivacyCard(
                            icon: "lock.shield.fill",
                            color: .shameAccent,
                            title: String(localized: "privacy.local.title"),
                            description: String(localized: "privacy.local.body")
                        )
                        PrivacyCard(
                            icon: "eye.slash.fill",
                            color: .shameSecondary,
                            title: String(localized: "privacy.notrack.title"),
                            description: String(localized: "privacy.notrack.body")
                        )
                        PrivacyCard(
                            icon: "trash.fill",
                            color: .shamePrimary,
                            title: String(localized: "privacy.delete.title"),
                            description: String(localized: "privacy.delete.body")
                        )

                        // The main sarcastic statement
                        Text(String(localized: "privacy.statement"))
                            .font(AppFonts.body(15))
                            .foregroundColor(.shameSubtext)
                            .multilineTextAlignment(.leading)
                            .padding(16)
                            .background(Color.shameCard)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 60)
                    .padding(.bottom, 24)
                }

                // Consent toggle
                VStack(spacing: 16) {
                    HStack(spacing: 14) {
                        Toggle("", isOn: $consentToggle)
                            .labelsHidden()
                            .tint(.shameAccent)

                        Text(String(localized: "privacy.toggle"))
                            .font(AppFonts.body(15))
                            .foregroundColor(consentToggle ? .shameText : .shameSubtext)
                            .onTapGesture { consentToggle.toggle() }
                    }
                    .padding(16)
                    .background(Color.shameCard)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .shakeAnimation(trigger: shakeTrigger)

                    Button {
                        if consentToggle {
                            onContinue()
                        } else {
                            shakeTrigger.toggle()
                        }
                    } label: {
                        Text(String(localized: "privacy.cta"))
                    }
                    .primaryButton()
                    .opacity(consentToggle ? 1.0 : 0.5)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.4).delay(0.1)) {
                showContent = true
            }
        }
    }
}

// MARK: — Privacy Card

struct PrivacyCard: View {
    let icon: String
    let color: Color
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(color.opacity(0.15))
                    .frame(width: 42, height: 42)
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(color)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(AppFonts.body(15))
                    .foregroundColor(.shameText)
                Text(description)
                    .font(AppFonts.caption())
                    .foregroundColor(.shameSubtext)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .shameCard()
    }
}
