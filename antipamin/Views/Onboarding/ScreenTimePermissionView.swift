import SwiftUI
import SwiftData

struct ScreenTimePermissionView: View {
    let onContinue: () -> Void

    @Environment(\.modelContext) private var context
    @Query private var profiles: [UserProfile]
    @State private var normMood: NormMood = .coveringEyes
    @State private var isRequesting: Bool = false
    @State private var showError: Bool = false

    var body: some View {
        ZStack {
            AppColors.gradient.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                AnimatedNorm(mood: normMood, size: 2.2)
                    .padding(.bottom, 32)

                VStack(spacing: 16) {
                    Text(String(localized: "screentime.title"))
                        .font(AppFonts.display(34))
                        .foregroundColor(.shameText)
                        .multilineTextAlignment(.center)

                    Text(String(localized: "screentime.subtitle"))
                        .font(AppFonts.body())
                        .foregroundColor(.shameSubtext)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 32)

                Spacer()

                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        PermissionRow(icon: "clock.fill",   text: String(localized: "screentime.access.time"))
                        PermissionRow(icon: "iphone",       text: String(localized: "screentime.access.pickups"))
                        PermissionRow(icon: "app.fill",     text: String(localized: "screentime.access.apps"))
                        PermissionRow(icon: "lock.fill",    text: String(localized: "screentime.access.privacy"))
                    }
                    .padding(18)
                    .shameCard()
                    .padding(.horizontal, 24)

                    if showError {
                        Text(String(localized: "screentime.error"))
                            .font(AppFonts.caption())
                            .foregroundColor(.shameSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }

                    Button {
                        requestScreenTimePermission()
                    } label: {
                        if isRequesting {
                            SarcasticLoadingView(message: "Bracing for impact")
                        } else {
                            Text(String(localized: "screentime.cta"))
                        }
                    }
                    .primaryButton()
                    .padding(.horizontal, 24)
                    .disabled(isRequesting)

                    Button { completeWithoutPermission() } label: {
                        Text(String(localized: "screentime.skip"))
                            .font(AppFonts.caption())
                            .foregroundColor(.shameSubtext)
                    }
                    .padding(.bottom, 48)
                }
            }
        }
    }

    private func requestScreenTimePermission() {
        isRequesting = true
        normMood = .horrified
        ScreenTimeService.shared.requestAuthorization { granted in
            Task { @MainActor in
                isRequesting = false
                if granted {
                    normMood = .disappointed
                    if let profile = profiles.first {
                        profile.hasGrantedScreenTime = true
                        try? context.save()
                    }
                    try? await Task.sleep(for: .milliseconds(500))
                    onContinue()
                } else {
                    normMood = .shrug
                    showError = true
                }
            }
        }
    }

    private func completeWithoutPermission() {
        normMood = .shrug
        Task {
            try? await Task.sleep(for: .milliseconds(300))
            onContinue()
        }
    }
}

struct PermissionRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.shameAccent)
                .frame(width: 24)
            Text(text)
                .font(AppFonts.caption())
                .foregroundColor(.shameSubtext)
            Spacer()
        }
    }
}
