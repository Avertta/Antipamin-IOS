import SwiftUI

struct LanguageSelectionView: View {
    let draft: ProfileDraft
    let onContinue: () -> Void

    @State private var selected: AppLanguage = .english
    @State private var appeared: Bool = false

    var body: some View {
        ZStack {
            AppColors.gradient.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 32) {
                    // Title
                    VStack(spacing: 8) {
                        Text(String(localized: "language.title"))
                            .font(AppFonts.display(38))
                            .foregroundColor(.shameText)
                            .multilineTextAlignment(.center)
                        Text(String(localized: "language.subtitle"))
                            .font(AppFonts.body())
                            .foregroundColor(.shameSubtext)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 24)

                    // Language options
                    VStack(spacing: 10) {
                        ForEach(AppLanguage.allCases, id: \.self) { lang in
                            LanguageRow(
                                lang: lang,
                                isSelected: selected == lang,
                                index: AppLanguage.allCases.firstIndex(of: lang) ?? 0,
                                appeared: appeared
                            ) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selected = lang
                                    draft.language = lang
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                }

                Spacer()

                Button(action: onContinue) {
                    Text(String(localized: "language.cta"))
                }
                .primaryButton()
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
        .onAppear {
            // Auto-detect system language
            let sysLang = Locale.current.language.languageCode?.identifier ?? "en"
            if let match = AppLanguage.allCases.first(where: { $0.rawValue == sysLang }) {
                selected = match
                draft.language = match
            }
            withAnimation(.easeOut(duration: 0.1)) { appeared = true }
        }
    }
}

struct LanguageRow: View {
    let lang: AppLanguage
    let isSelected: Bool
    let index: Int
    let appeared: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                Text(lang.flag)
                    .font(.system(size: 28))
                Text(lang.displayName)
                    .font(AppFonts.headline())
                    .foregroundColor(.shameText)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.shameAccent)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isSelected ? Color.shamePrimary.opacity(0.15) : Color.shameCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(isSelected ? Color.shamePrimary : Color.shameCardAlt, lineWidth: isSelected ? 2 : 1)
                    )
            )
        }
        .buttonStyle(.plain)
        .scaleEffect(appeared ? 1 : 0.85)
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.4, dampingFraction: 0.7).delay(Double(index) * 0.07), value: appeared)
    }
}
