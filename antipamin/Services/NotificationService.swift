import Foundation
import UserNotifications
import SwiftData

private struct NotifContent {
    let body: String
    let category: String
}

final class NotificationService: @unchecked Sendable {
    static let shared = NotificationService()
    private init() {}

    // MARK: — Request Permission

    func requestPermission(completion: @escaping @Sendable (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .sound, .badge]
        ) { granted, _ in
            completion(granted)
        }
    }

    // MARK: — Schedule Notifications

    func scheduleNotifications(for profile: UserProfile) {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()

        let perDay = min(profile.notificationsPerDay, 8)
        let notifications = buildNotificationPool(for: profile).shuffled()
        let times = generateScheduleTimes(
            perDay: perDay,
            quietStart: profile.quietHoursStart,
            quietEnd: profile.quietHoursEnd
        )

        for (i, time) in times.prefix(notifications.count).enumerated() {
            let content = UNMutableNotificationContent()
            let notif = notifications[i % notifications.count]
            content.body = notif.body
            content.categoryIdentifier = notif.category
            content.sound = .default

            var components = Calendar.current.dateComponents([.hour, .minute], from: time)
            components.second = 0
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request = UNNotificationRequest(
                identifier: "antipamin-\(i)-\(UUID().uuidString.prefix(8))",
                content: content,
                trigger: trigger
            )
            UNUserNotificationCenter.current().add(request)
        }

        scheduleLateNightNotifications()
        scheduleMorningNotification()
    }

    // MARK: — Notification Pool

    private func buildNotificationPool(for profile: UserProfile) -> [NotifContent] {
        var pool: [NotifContent] = []
        pool += baseMotivational
        pool += baseFactual
        pool += baseExistential
        pool += baseInsults
        pool += occupationSpecific(for: profile.occupation)
        return pool
    }

    private var baseMotivational: [NotifContent] { [
        .init(body: "The world didn't end while your phone was in your pocket. Wild.", category: "motivational"),
        .init(body: "You managed to exist for 2 hours without checking. Gold star. Go back to ignoring your actual life now.", category: "motivational"),
        .init(body: "Remember when people just... sat and thought? No? Exactly.", category: "motivational"),
        .init(body: "Your future self is either proud of you or laughing. Only one of those is good.", category: "motivational"),
        .init(body: "The phone will survive without you for 20 minutes. The experiment remains ongoing.", category: "motivational"),
    ]}

    private var baseFactual: [NotifContent] { [
        .init(body: "Average attention span in 2004: 12 seconds. Now: 8 seconds. Goldfish: 9 seconds. You lost to a goldfish.", category: "factual"),
        .init(body: "Studies show 87% of people check their phone within 5 minutes of waking. You're part of that study. Right now.", category: "factual"),
        .init(body: "The average person checks their phone 96 times a day. That's once every 10 minutes. How are you tracking?", category: "factual"),
        .init(body: "Phantom phone vibration syndrome is real. 89% of people experience it. Including you. Definitely including you.", category: "factual"),
    ]}

    private var baseExistential: [NotifContent] { [
        .init(body: "No one will put 'they really scrolled a lot' on your tombstone. Probably.", category: "existential"),
        .init(body: "Every minute on the phone is a minute not spent on something you'll remember.", category: "existential"),
        .init(body: "In 10 years you won't remember what you were scrolling right now. In 10 minutes you won't either.", category: "existential"),
        .init(body: "The content you're consuming is designed by people who don't use it. Interesting detail.", category: "existential"),
    ]}

    private var baseInsults: [NotifContent] { [
        .init(body: "Put it down. Seriously. I'm not joking. PUT IT DOWN.", category: "insult"),
        .init(body: "The irony of you reading this ON YOUR PHONE is not lost on me.", category: "insult"),
        .init(body: "You opened this app from inside the app you're addicted to. Think about that.", category: "insult"),
        .init(body: "This notification is part of the problem. You reading it is also part of the problem.", category: "insult"),
    ]}

    private func occupationSpecific(for occupation: Occupation) -> [NotifContent] {
        switch occupation {
        case .student:
            return [
                .init(body: "Your professor knows you're on your phone. They just stopped caring. Maybe you should too.", category: "occupation"),
                .init(body: "The assignment due at midnight won't do itself. Although honestly, at this point, maybe it should.", category: "occupation"),
                .init(body: "Your GPA is calling. Oh wait — you declined that call to check Instagram.", category: "occupation"),
                .init(body: "Exam soon. Current study time: minimal. TikTok time today: considerable. Cool strategy.", category: "occupation"),
                .init(body: "The library exists. Physical books exist. You know, for the vibes at least.", category: "occupation"),
            ]
        case .whiteCollar:
            return [
                .init(body: "The meeting you're in right now — they can all see you scrolling.", category: "occupation"),
                .init(body: "Your LinkedIn profile says 'passionate, driven professional.' Your screen time says otherwise.", category: "occupation"),
                .init(body: "The promotion isn't going to come from Instagram. Unfortunately.", category: "occupation"),
                .init(body: "The 'quick check' you did 30+ times today wasn't quick.", category: "occupation"),
            ]
        case .blueCollar:
            return [
                .init(body: "Your hands built things today. Then spent hours scrolling about nothing. The hands deserve better.", category: "occupation"),
                .init(body: "Honest work, honest exhaustion — and then you spend your rest time here. Bold choice.", category: "occupation"),
            ]
        case .stayAtHome:
            return [
                .init(body: "The kids noticed you were on your phone. They noticed.", category: "occupation"),
                .init(body: "You had quiet time today. You spent most of it here. This is a safe space to reflect on that.", category: "occupation"),
            ]
        case .freelancer:
            return [
                .init(body: "Clients are waiting. Invoices aren't sending themselves. But sure — one more reel.", category: "occupation"),
                .init(body: "You work for yourself, which means you're also your own worst boss. This is evidence.", category: "occupation"),
            ]
        case .entrepreneur:
            return [
                .init(body: "Elon sleeps 6 hours. You sleep 5 and spend the other hour scrolling about Elon.", category: "occupation"),
                .init(body: "Your MVP won't ship while you're on LinkedIn telling everyone about your MVP.", category: "occupation"),
            ]
        case .creative:
            return [
                .init(body: "Inspiration isn't on Instagram. Well — it is, but it's not YOUR inspiration.", category: "occupation"),
                .init(body: "Every great creative work started with someone NOT scrolling. Historical fact.", category: "occupation"),
                .init(body: "The blank canvas/page/document is still blank. The phone is very full though.", category: "occupation"),
            ]
        case .unemployed:
            return [
                .init(body: "Job listings exist. Indeed.com exists. LinkedIn exists for actual job searching.", category: "occupation"),
                .init(body: "Free time is either an opportunity or a black hole. Currently trending toward the latter.", category: "occupation"),
            ]
        case .retired:
            return [
                .init(body: "You earned this time. All of it. Please spend some of it NOT here.", category: "occupation"),
                .init(body: "There are grandchildren/gardens/books/sunsets available for your consideration.", category: "occupation"),
            ]
        case .healthcare:
            return [
                .init(body: "You spend your days caring for others. Maybe care for yourself by putting this down.", category: "occupation"),
            ]
        case .retail:
            return [
                .init(body: "You're on your feet all day then sit and stare at a small screen. Your eyes. Your poor eyes.", category: "occupation"),
            ]
        case .complicated:
            return [
                .init(body: "You said it's complicated. Fair. So is your relationship with this phone.", category: "occupation"),
            ]
        }
    }

    // MARK: — Late Night

    private func scheduleLateNightNotifications() {
        let messages = [
            "It's late. This is the part where you say 'just 5 more minutes' and it's 1am.",
            "Sleep deprivation and phone addiction are close friends. They're both here with you right now.",
            "The content will still be there tomorrow. Your REM sleep will not.",
            "Blue light, cortisol, regret — the three things that come with late-night scrolling. All three are real.",
        ]
        for (i, msg) in messages.enumerated() {
            let content = UNMutableNotificationContent()
            content.body = msg
            content.categoryIdentifier = "late_night"
            content.sound = .default
            var components = DateComponents()
            components.hour = 22 + (i / 2)
            components.minute = (i % 2) * 30
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            UNUserNotificationCenter.current().add(
                UNNotificationRequest(identifier: "late-night-\(i)", content: content, trigger: trigger)
            )
        }
    }

    private func scheduleMorningNotification() {
        let content = UNMutableNotificationContent()
        content.body = "New day. Fresh start. The phone has been charged and is ready to disappoint you. Try not to let it."
        content.categoryIdentifier = "morning"
        content.sound = .default
        var components = DateComponents()
        components.hour = 8
        components.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        UNUserNotificationCenter.current().add(
            UNNotificationRequest(identifier: "morning-checkin", content: content, trigger: trigger)
        )
    }

    // MARK: — In-App Warning

    func sendInAppWarning(triggerCount: Int, username: String) {
        let messages = [
            "You've been on antipamin for 5 minutes. This app is specifically designed to make you NOT be on your phone. You are using it wrong. Please leave.",
            "You're still here. I want you to think about what you've done. The irony has become too large for this screen. GET OUT.",
            "I CANNOT HELP YOU IF YOU WON'T LEAVE. THIS IS NOT A SOCIAL MEDIA APP. THIS IS AN INTERVENTION. YOU ARE RUINING THE INTERVENTION. GOODBYE."
        ]
        let content = UNMutableNotificationContent()
        content.body = messages[min(triggerCount - 1, messages.count - 1)]
        content.categoryIdentifier = "in_app_warning"
        content.sound = .defaultCritical
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.5, repeats: false)
        UNUserNotificationCenter.current().add(
            UNNotificationRequest(identifier: "in-app-warning-\(triggerCount)", content: content, trigger: trigger)
        )
    }

    // MARK: — Schedule Helpers

    private func generateScheduleTimes(perDay: Int, quietStart: Int, quietEnd: Int) -> [Date] {
        var activeHours: [Int] = []
        for h in 0..<24 {
            let inQuiet: Bool
            if quietStart <= quietEnd {
                inQuiet = h >= quietStart && h < quietEnd
            } else {
                inQuiet = h >= quietStart || h < quietEnd
            }
            if !inQuiet { activeHours.append(h) }
        }
        guard !activeHours.isEmpty else { return [] }

        var times: [Date] = []
        let step = max(1, activeHours.count / perDay)
        let calendar = Calendar.current
        let now = Date()

        for i in stride(from: 0, to: activeHours.count, by: step) {
            guard times.count < perDay else { break }
            var components = calendar.dateComponents([.year, .month, .day], from: now)
            components.hour = activeHours[i]
            components.minute = Int.random(in: 0...55)
            if let date = calendar.date(from: components) {
                times.append(date)
            }
        }
        return times
    }

    // MARK: — Log

    @MainActor
    func logNotification(body: String, category: String, context: ModelContext) {
        let entry = NotificationLogEntry(body: body, category: category)
        context.insert(entry)
        try? context.save()
    }
}
