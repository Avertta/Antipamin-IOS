import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.modelContext) private var context
    @Query private var profiles: [UserProfile]
    @Query private var achievements: [Achievement]

    @State private var showDeleteAlert: Bool = false
    @State private var showExportSheet: Bool = false
    @State private var showAchievements: Bool = false
    @State private var showNotificationSettings: Bool = false
    @State private var showAbout: Bool = false
    @State private var normPokeCount: Int = 0

    private var profile: UserProfile? { profiles.first }

    var body: some View {
        ZStack {
            AppColors.gradient.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header — archetype + avatar
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(Color.shamePrimary.opacity(0.12))
                                .frame(width: 100, height: 100)
                            Text(profile?.archetype.icon ?? "🧟")
                                .font(.system(size: 52))
                        }
                        .onTapGesture { normPokeCount += 1 }

                        VStack(spacing: 4) {
                            Text(profile?.username.isEmpty == false ? profile!.username : "Mysterious User")
                                .font(AppFonts.display(26))
                                .foregroundColor(.shameText)
                            Text((profile?.archetype.rawValue ?? "Unknown").uppercased())
                                .font(AppFonts.fine())
                                .foregroundColor(.shamePrimary)
                                .tracking(2)
                            if normPokeCount >= 3 {
                                Text(String(localized: "profile.poke.easter_egg"))
                                    .font(AppFonts.fine())
                                    .foregroundColor(.shameSubtext)
                                    .italic()
                                    .transition(.opacity)
                                    .animation(.easeIn, value: normPokeCount)
                            }
                        }
                    }
                    .padding(.top, 60)

                    // Profile info section
                    VStack(spacing: 2) {
                        ShameSectionHeader(title: String(localized: "profile.section.info"))
                            .padding(.horizontal, 24)

                        ProfileInfoRow(label: "Age", value: profile.map { "\($0.age)" } ?? "—")
                        ProfileInfoRow(label: "Occupation", value: profile?.occupation.rawValue ?? "—")
                        ProfileInfoRow(label: "Activity", value: profile?.activity.rawValue ?? "—")
                        ProfileInfoRow(label: "Archetype", value: profile.map { "\($0.archetype.icon) \($0.archetype.rawValue)" } ?? "—")
                    }
                    .padding(.horizontal, 24)

                    // Settings section
                    VStack(spacing: 2) {
                        ShameSectionHeader(title: String(localized: "profile.section.settings"))
                            .padding(.horizontal, 24)

                        ProfileActionRow(icon: "bell.fill", label: String(localized: "profile.notifications"), color: .shameSecondary) {
                            showNotificationSettings = true
                        }

                        ProfileActionRow(icon: "trophy.fill", label: String(localized: "profile.achievements"), color: .shameAccent) {
                            showAchievements = true
                        }

                        ProfileActionRow(icon: "globe", label: String(localized: "profile.language"), color: Color(hex: "#0A84FF")) {
                            // Language picker handled inline
                        }
                    }
                    .padding(.horizontal, 24)

                    // Last 5 notifications preview
                    NotificationPreviewSection()
                        .padding(.horizontal, 24)

                    // Privacy section
                    VStack(spacing: 2) {
                        ShameSectionHeader(title: String(localized: "profile.section.privacy"))
                            .padding(.horizontal, 24)

                        ProfileActionRow(icon: "square.and.arrow.up.fill", label: String(localized: "profile.export"), color: .shameAccent) {
                            showExportSheet = true
                        }

                        ProfileActionRow(icon: "trash.fill", label: String(localized: "profile.delete"), color: .shamePrimary) {
                            showDeleteAlert = true
                        }
                    }
                    .padding(.horizontal, 24)

                    // About
                    ProfileActionRow(icon: "info.circle.fill", label: String(localized: "profile.about"), color: Color(hex: "#636366")) {
                        showAbout = true
                    }
                    .padding(.horizontal, 24)

                    // Supporter IAP
                    SupporterIAPView(profile: profile)
                        .padding(.horizontal, 24)

                    Color.clear.frame(height: 100)
                }
            }
        }
        .sheet(isPresented: $showNotificationSettings) {
            NotificationSettingsView()
        }
        .sheet(isPresented: $showAchievements) {
            AchievementsView()
        }
        .sheet(isPresented: $showAbout) {
            AboutView()
        }
        .alert(String(localized: "profile.delete.confirm.title"), isPresented: $showDeleteAlert) {
            Button(String(localized: "profile.delete.confirm.action"), role: .destructive) {
                deleteAllData()
            }
            Button(String(localized: "common.cancel"), role: .cancel) {}
        } message: {
            Text(String(localized: "profile.delete.confirm.message"))
        }
        .sheet(isPresented: $showExportSheet) {
            DataExportView()
        }
    }

    private func deleteAllData() {
        try? context.delete(model: UserProfile.self)
        try? context.delete(model: DailyUsageRecord.self)
        try? context.delete(model: Achievement.self)
        try? context.delete(model: NotificationLogEntry.self)
        try? context.save()
        // Reset to onboarding
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}

// MARK: — Profile Info Row

struct ProfileInfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(AppFonts.body(15))
                .foregroundColor(.shameSubtext)
            Spacer()
            Text(value)
                .font(AppFonts.body(15))
                .foregroundColor(.shameText)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(Color.shameCard)
    }
}

// MARK: — Profile Action Row

struct ProfileActionRow: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(color.opacity(0.15))
                        .frame(width: 34, height: 34)
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(color)
                }
                Text(label)
                    .font(AppFonts.body(15))
                    .foregroundColor(.shameText)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.shameSubtext)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.shameCard)
        }
        .buttonStyle(.plain)
    }
}

// MARK: — Notification Preview

struct NotificationPreviewSection: View {
    @Query(sort: \NotificationLogEntry.sentAt, order: .reverse) private var logs: [NotificationLogEntry]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ShameSectionHeader(title: String(localized: "profile.notifications.recent"))

            if logs.isEmpty {
                Text(String(localized: "profile.notifications.none"))
                    .font(AppFonts.caption())
                    .foregroundColor(.shameSubtext)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .shameCard()
            } else {
                ForEach(logs.prefix(5)) { log in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(log.body)
                            .font(AppFonts.caption(13))
                            .foregroundColor(.shameText)
                            .lineLimit(2)
                        Text(log.sentAt.formatted(.relative(presentation: .named)))
                            .font(AppFonts.fine())
                            .foregroundColor(.shameSubtext)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .shameCard()
                }
            }
        }
    }
}

// MARK: — Supporter IAP

struct SupporterIAPView: View {
    let profile: UserProfile?
    @State private var normLookedUp: Bool = false

    var body: some View {
        if profile?.isSupporterIAP == true {
            HStack(spacing: 12) {
                Text("❤️")
                    .font(.system(size: 24))
                VStack(alignment: .leading, spacing: 2) {
                    Text(String(localized: "supporter.title"))
                        .font(AppFonts.headline(15))
                        .foregroundColor(.shamePrimary)
                    Text(String(localized: "supporter.subtitle"))
                        .font(AppFonts.caption())
                        .foregroundColor(.shameSubtext)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .shameCard()
        } else {
            Button {
                // Trigger StoreKit IAP flow
                triggerSupporterPurchase()
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(String(localized: "supporter.buy.title"))
                            .font(AppFonts.headline(15))
                            .foregroundColor(.shameText)
                        Text(String(localized: "supporter.buy.subtitle"))
                            .font(AppFonts.caption())
                            .foregroundColor(.shameSubtext)
                    }
                    Spacer()
                    Text("$2.99")
                        .font(AppFonts.headline())
                        .foregroundColor(.shamePrimary)
                }
                .padding(16)
                .shameCard()
            }
            .buttonStyle(.plain)
        }
    }

    private func triggerSupporterPurchase() {
        // StoreKit integration placeholder
        // In production: use StoreKit 2 Product.products(for:) and purchase flow
        normLookedUp = true
    }
}

// MARK: — Data Export View

struct DataExportView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query private var records: [DailyUsageRecord]

    @State private var exportText: String = ""

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.gradient.ignoresSafeArea()
                VStack(spacing: 20) {
                    Text(String(localized: "export.title"))
                        .font(AppFonts.headline())
                        .foregroundColor(.shameText)
                        .padding(.top, 20)

                    Text(String(localized: "export.description"))
                        .font(AppFonts.body())
                        .foregroundColor(.shameSubtext)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)

                    Button {
                        generateExport()
                    } label: {
                        Text(String(localized: "export.generate"))
                    }
                    .primaryButton()
                    .padding(.horizontal, 24)

                    if !exportText.isEmpty {
                        ShareLink(item: exportText) {
                            Text(String(localized: "export.share"))
                                .secondaryButton()
                        }
                        .padding(.horizontal, 24)
                    }

                    Spacer()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(String(localized: "common.done")) { dismiss() }
                        .foregroundColor(.shamePrimary)
                }
            }
        }
    }

    private func generateExport() {
        var lines = ["antipamin Data Export", "Generated: \(Date().formatted())", ""]
        for r in records.sorted(by: { $0.date < $1.date }) {
            lines.append("\(r.date.formatted(.dateTime.year().month().day())): \(r.formattedDuration), \(r.pickupCount) pickups")
        }
        exportText = lines.joined(separator: "\n")
    }
}

// MARK: — About View

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.gradient.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        AnimatedNorm(mood: .idle, size: 2.0)
                            .padding(.top, 32)

                        Text(String(localized: "about.title"))
                            .font(AppFonts.display(28))
                            .foregroundColor(.shameText)
                            .multilineTextAlignment(.center)

                        Text(String(localized: "about.body"))
                            .font(AppFonts.body())
                            .foregroundColor(.shameSubtext)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                            .padding(.horizontal, 32)

                        VStack(spacing: 4) {
                            Text(String(localized: "about.version"))
                                .font(AppFonts.fine())
                                .foregroundColor(.shameSubtext)
                            Text(String(localized: "about.tagline"))
                                .font(AppFonts.fine())
                                .foregroundColor(.shameSubtext)
                                .italic()
                        }

                        Color.clear.frame(height: 60)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(String(localized: "common.done")) { dismiss() }
                        .foregroundColor(.shamePrimary)
                }
            }
        }
    }
}
