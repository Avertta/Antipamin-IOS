import SwiftUI
import SwiftData

struct NotificationsLogView: View {
    @Query(sort: \NotificationLogEntry.sentAt, order: .reverse) private var logs: [NotificationLogEntry]

    var body: some View {
        ZStack {
            AppColors.gradient.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(String(localized: "notiflog.title"))
                            .font(AppFonts.display(30))
                            .foregroundColor(.shameText)
                        Text(String(localized: "notiflog.subtitle"))
                            .font(AppFonts.caption())
                            .foregroundColor(.shameSubtext)
                    }
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                .padding(.bottom, 16)

                if logs.isEmpty {
                    Spacer()
                    SarcasticEmptyState(
                        icon: "🔔",
                        title: String(localized: "notiflog.empty.title"),
                        subtitle: String(localized: "notiflog.empty.subtitle")
                    )
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 10) {
                            ForEach(logs) { log in
                                NotifLogCard(log: log)
                                    .padding(.horizontal, 24)
                            }
                            Color.clear.frame(height: 100)
                        }
                    }
                }
            }
        }
    }
}

struct NotifLogCard: View {
    let log: NotificationLogEntry

    private var categoryColor: Color {
        switch log.category {
        case "motivational": return .shameAccent
        case "factual":      return .shameSecondary
        case "existential":  return Color(hex: "#AF52DE")
        case "insult":       return .shamePrimary
        default:             return Color(hex: "#636366")
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 3)
                .fill(categoryColor)
                .frame(width: 4)

            VStack(alignment: .leading, spacing: 6) {
                Text(log.body)
                    .font(AppFonts.body(14))
                    .foregroundColor(.shameText)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 6) {
                    Text(log.category.capitalized)
                        .font(AppFonts.fine())
                        .foregroundColor(categoryColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(categoryColor.opacity(0.12))
                        .clipShape(Capsule())

                    Text(log.sentAt.formatted(.relative(presentation: .named)))
                        .font(AppFonts.fine())
                        .foregroundColor(.shameSubtext)
                }
            }
        }
        .padding(16)
        .background(Color.shameCard)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
