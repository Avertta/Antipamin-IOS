import Foundation
import SwiftData

@Model
final class DailyUsageRecord {
    var id: UUID
    var date: Date
    var totalMinutes: Int
    var pickupCount: Int
    var hourlyMinutes: [Int]      // 24 values, one per hour
    var categoryMinutes: [String: Int]  // category → minutes

    init(date: Date = Date(), totalMinutes: Int = 0, pickupCount: Int = 0) {
        self.id = UUID()
        self.date = Calendar.current.startOfDay(for: date)
        self.totalMinutes = totalMinutes
        self.pickupCount = pickupCount
        self.hourlyMinutes = Array(repeating: 0, count: 24)
        self.categoryMinutes = [:]
    }

    var totalHours: Double { Double(totalMinutes) / 60.0 }

    var formattedDuration: String {
        let h = totalMinutes / 60
        let m = totalMinutes % 60
        if h == 0 { return "\(m)m" }
        if m == 0 { return "\(h)h" }
        return "\(h)h \(m)m"
    }

    var pickupFrequencyDescription: String {
        guard pickupCount > 0 else { return "No pickups recorded." }
        let wakeMinutes = 16 * 60
        let interval = wakeMinutes / pickupCount
        return "That's once every \(interval) minutes."
    }

    var peakHour: Int {
        hourlyMinutes.enumerated().max(by: { $0.element < $1.element })?.offset ?? 0
    }

    var peakHourLabel: String {
        let h = peakHour
        let period = h < 12 ? "am" : "pm"
        let displayH = h == 0 ? 12 : (h > 12 ? h - 12 : h)
        return "\(displayH)\(period)"
    }

    var sarcasticPeakComment: String {
        switch peakHour {
        case 0...5:   return "Ah yes. \(peakHourLabel). Truly the hour of regret."
        case 6...8:   return "Good morning. Your phone says good morning too. It's been waiting."
        case 9...11:  return "Peak productivity hours. Used productively."
        case 12...13: return "Lunch break. Your food got cold. The feed did not."
        case 14...17: return "The afternoon slump is real. Your phone knows this."
        case 18...20: return "Evening. Theoretically family time. Apparently not."
        case 21...22: return "Ah yes. \(peakHourLabel). Classic."
        default:      return "It's past midnight. The content will still be here tomorrow. You will not."
        }
    }
}

@Model
final class Achievement {
    var id: UUID
    var slug: String     // e.g. "used-less-1", "used-less-again"
    var title: String
    var subtitle: String
    var earnedAt: Date

    init(slug: String, title: String, subtitle: String) {
        self.id = UUID()
        self.slug = slug
        self.title = title
        self.subtitle = subtitle
        self.earnedAt = Date()
    }

    static let templates: [(slug: String, title: String, subtitle: String)] = [
        ("less-1",       "Used phone less.",    "Nice."),
        ("less-2",       "Did it again.",        "Okay."),
        ("less-3",       "Still going.",         "Okay."),
        ("week-1",       "A week of less.",      "You're still here. Good."),
        ("week-2",       "Two weeks.",           "This is mildly impressive."),
        ("month-1",      "One month.",           "Norm nodded. That's all you're getting."),
        ("morning-free", "No phone first 30min.","The morning survived without it."),
        ("no-midnight",  "Slept before 11pm.",   "Revolutionary."),
        ("supporter",    "Supporter.",           "Norm looked up. Briefly.")
    ]
}

// MARK: — Notification Log

@Model
final class NotificationLogEntry {
    var id: UUID
    var sentAt: Date
    var body: String
    var category: String

    init(body: String, category: String) {
        self.id = UUID()
        self.sentAt = Date()
        self.body = body
        self.category = category
    }
}
