import SwiftUI
import SwiftData

struct AchievementsView: View {
    @Environment(\.dismiss) private var dismiss
    @Query private var achievements: [Achievement]

    @State private var normReacted: Bool = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.gradient.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Norm's reaction to you seeking validation
                        VStack(spacing: 8) {
                            AnimatedNorm(mood: .judging, size: 1.6)
                                .onAppear {
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                        normReacted = true
                                    }
                                }

                            if normReacted {
                                Text(String(localized: "achievements.norm_reaction"))
                                    .font(AppFonts.body())
                                    .foregroundColor(.shameSubtext)
                                    .italic()
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 32)
                                    .transition(.move(edge: .bottom).combined(with: .opacity))
                                    .animation(.spring(response: 0.4), value: normReacted)
                            }
                        }
                        .padding(.top, 24)

                        if achievements.isEmpty {
                            SarcasticEmptyState(
                                icon: "🏆",
                                title: String(localized: "achievements.empty.title"),
                                subtitle: String(localized: "achievements.empty.subtitle")
                            )
                        } else {
                            VStack(spacing: 12) {
                                ForEach(achievements.sorted(by: { $0.earnedAt > $1.earnedAt })) { badge in
                                    AchievementRow(achievement: badge)
                                }
                            }
                            .padding(.horizontal, 24)
                        }

                        // All available badges (locked)
                        VStack(alignment: .leading, spacing: 12) {
                            ShameSectionHeader(title: String(localized: "achievements.all"))
                                .padding(.horizontal, 24)

                            ForEach(Achievement.templates, id: \.slug) { template in
                                let earned = achievements.contains(where: { $0.slug == template.slug })
                                LockedAchievementRow(
                                    title: template.title,
                                    subtitle: template.subtitle,
                                    isEarned: earned
                                )
                                .padding(.horizontal, 24)
                            }
                        }

                        Color.clear.frame(height: 80)
                    }
                }
            }
            .navigationTitle(String(localized: "achievements.title"))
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

struct AchievementRow: View {
    let achievement: Achievement

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.shameAccent.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: "checkmark.seal.fill")
                    .foregroundColor(.shameAccent)
                    .font(.system(size: 20))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(achievement.title)
                    .font(AppFonts.headline(15))
                    .foregroundColor(.shameText)
                Text(achievement.subtitle)
                    .font(AppFonts.caption())
                    .foregroundColor(.shameSubtext)
            }
            Spacer()
            Text(achievement.earnedAt.formatted(.dateTime.month(.abbreviated).day()))
                .font(AppFonts.fine())
                .foregroundColor(.shameSubtext)
        }
        .padding(14)
        .shameCard()
    }
}

struct LockedAchievementRow: View {
    let title: String
    let subtitle: String
    let isEarned: Bool

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.shameCardAlt.opacity(0.5))
                    .frame(width: 44, height: 44)
                Image(systemName: isEarned ? "checkmark.seal.fill" : "seal")
                    .foregroundColor(isEarned ? .shameAccent : .shameSubtext)
                    .font(.system(size: 20))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppFonts.caption(14))
                    .foregroundColor(isEarned ? .shameText : .shameSubtext)
                Text(subtitle)
                    .font(AppFonts.fine())
                    .foregroundColor(.shameSubtext)
            }
            Spacer()
        }
        .opacity(isEarned ? 1.0 : 0.5)
    }
}
