import SwiftUI
import SwiftData

struct NotificationSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query private var profiles: [UserProfile]

    @State private var selectedIntensity: NotificationIntensity = .honest
    @State private var quietStart: Int = 22
    @State private var quietEnd: Int = 8
    @State private var notifPerDay: Int = 5
    @State private var showDisclaimer: Bool = false

    private var profile: UserProfile? { profiles.first }

    let perDayOptions: [Int] = [3, 5, 8, -1]  // -1 = "However many it takes"

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.gradient.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Intensity section (all identical)
                        VStack(alignment: .leading, spacing: 12) {
                            ShameSectionHeader(title: String(localized: "settings.intensity.title"))

                            VStack(spacing: 8) {
                                ForEach(NotificationIntensity.allCases, id: \.self) { intensity in
                                    IntensitySettingRow(
                                        intensity: intensity,
                                        isSelected: selectedIntensity == intensity
                                    ) {
                                        withAnimation(.spring(response: 0.3)) {
                                            selectedIntensity = intensity
                                            showDisclaimer = true
                                        }
                                    }
                                }
                            }

                            if showDisclaimer {
                                Text(String(localized: "settings.intensity.disclaimer"))
                                    .font(AppFonts.fine())
                                    .foregroundColor(.shameSubtext)
                                    .italic()
                                    .multilineTextAlignment(.center)
                                    .padding(12)
                                    .frame(maxWidth: .infinity)
                                    .background(Color.shameCard)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                    .transition(.move(edge: .top).combined(with: .opacity))
                            }
                        }

                        // Quiet Hours
                        VStack(alignment: .leading, spacing: 12) {
                            ShameSectionHeader(title: String(localized: "settings.quiet.title"))

                            VStack(spacing: 8) {
                                HStack {
                                    Text(String(localized: "settings.quiet.start"))
                                        .font(AppFonts.body())
                                        .foregroundColor(.shameSubtext)
                                    Spacer()
                                    Picker("", selection: $quietStart) {
                                        ForEach(0..<24, id: \.self) { h in
                                            Text(hourLabel(h)).tag(h)
                                        }
                                    }
                                    .tint(.shamePrimary)
                                }
                                .padding(16)
                                .background(Color.shameCard)
                                .clipShape(RoundedRectangle(cornerRadius: 12))

                                HStack {
                                    Text(String(localized: "settings.quiet.end"))
                                        .font(AppFonts.body())
                                        .foregroundColor(.shameSubtext)
                                    Spacer()
                                    Picker("", selection: $quietEnd) {
                                        ForEach(0..<24, id: \.self) { h in
                                            Text(hourLabel(h)).tag(h)
                                        }
                                    }
                                    .tint(.shamePrimary)
                                }
                                .padding(16)
                                .background(Color.shameCard)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }

                            Text(String(localized: "settings.quiet.note"))
                                .font(AppFonts.fine())
                                .foregroundColor(.shameSubtext)
                                .italic()
                        }

                        // Frequency
                        VStack(alignment: .leading, spacing: 12) {
                            ShameSectionHeader(title: String(localized: "settings.frequency.title"))

                            HStack(spacing: 8) {
                                ForEach(perDayOptions, id: \.self) { opt in
                                    Button {
                                        withAnimation(.spring(response: 0.3)) { notifPerDay = opt }
                                    } label: {
                                        VStack(spacing: 4) {
                                            Text(opt == -1 ? "∞" : "\(opt)")
                                                .font(AppFonts.headline(20))
                                                .foregroundColor(notifPerDay == opt ? .white : .shameSubtext)
                                            if opt == -1 {
                                                Text("Whatever\nit takes")
                                                    .font(AppFonts.fine(9))
                                                    .foregroundColor(notifPerDay == opt ? .white.opacity(0.7) : .shameSubtext)
                                                    .multilineTextAlignment(.center)
                                            } else {
                                                Text("per day")
                                                    .font(AppFonts.fine(9))
                                                    .foregroundColor(notifPerDay == opt ? .white.opacity(0.7) : .shameSubtext)
                                            }
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12)
                                                .fill(notifPerDay == opt ? Color.shamePrimary : Color.shameCard)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                    .animation(.spring(response: 0.3), value: notifPerDay)
                                }
                            }
                        }

                        Button(action: saveSettings) {
                            Text(String(localized: "settings.save"))
                        }
                        .primaryButton()

                        Color.clear.frame(height: 60)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                }
            }
            .navigationTitle(String(localized: "settings.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(String(localized: "common.done")) { dismiss() }
                        .foregroundColor(.shamePrimary)
                }
            }
        }
        .onAppear {
            if let p = profile {
                selectedIntensity = p.notificationIntensity
                quietStart = p.quietHoursStart
                quietEnd = p.quietHoursEnd
                notifPerDay = p.notificationsPerDay
            }
        }
    }

    private func saveSettings() {
        guard let p = profile else { return }
        p.notificationIntensity = selectedIntensity
        p.quietHoursStart = quietStart
        p.quietHoursEnd = quietEnd
        p.notificationsPerDay = notifPerDay == -1 ? 8 : notifPerDay
        try? context.save()
        NotificationService.shared.scheduleNotifications(for: p)
        dismiss()
    }

    private func hourLabel(_ h: Int) -> String {
        let period = h < 12 ? "AM" : "PM"
        let display = h == 0 ? 12 : (h > 12 ? h - 12 : h)
        return "\(display):00 \(period)"
    }
}

struct IntensitySettingRow: View {
    let intensity: NotificationIntensity
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack {
                Text(intensity.rawValue)
                    .font(AppFonts.body(15))
                    .foregroundColor(.shameText)
                Spacer()
                ZStack {
                    Circle()
                        .stroke(isSelected ? Color.shamePrimary : Color.shameCardAlt, lineWidth: 2)
                        .frame(width: 22, height: 22)
                    if isSelected {
                        Circle().fill(Color.shamePrimary).frame(width: 12, height: 12)
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.shamePrimary.opacity(0.1) : Color.shameCard)
            )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3), value: isSelected)
    }
}
