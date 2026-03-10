import SwiftUI
import SwiftData

@Observable
@MainActor
final class AppState {

    // MARK: — Navigation
    enum AppPhase {
        case onboarding
        case profileCreation
        case main
    }

    var phase: AppPhase = .onboarding
    var selectedTab: Int = 1

    // MARK: — In-App Usage Timer (5-minute rule)
    var appOpenedAt: Date? = nil
    var inAppMinutes: Int = 0
    var showFiveMinuteWarning: Bool = false
    var fiveMinuteTriggerCount: Int = 0

    // MARK: — Notification toast
    var toastMessage: String? = nil
    var showToast: Bool = false

    // MARK: — Reward
    var showRewardScreen: Bool = false

    // MARK: — Profile draft (used during profile creation)
    var draft = ProfileDraft()

    // MARK: — Cached usage data
    var todayMinutes: Int = 0
    var todayPickups: Int = 0
    var currentStreak: Int = 0
    var weekUsage: [Int] = Array(repeating: 0, count: 7)
    var hourlyUsage: [Int] = Array(repeating: 0, count: 24)

    // MARK: — Helpers
    func showToastMessage(_ message: String) {
        toastMessage = message
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            showToast = true
        }
        Task {
            try? await Task.sleep(for: .seconds(3.5))
            withAnimation(.easeOut(duration: 0.3)) {
                self.showToast = false
            }
        }
    }

    func recordAppOpened() {
        appOpenedAt = Date()
        fiveMinuteTriggerCount = 0
    }

    func recordAppClosed() {
        appOpenedAt = nil
        inAppMinutes = 0
        fiveMinuteTriggerCount = 0
        showFiveMinuteWarning = false
    }

    func checkInAppUsage() {
        guard let opened = appOpenedAt else { return }
        let elapsed = Int(Date().timeIntervalSince(opened) / 60)
        inAppMinutes = elapsed

        if elapsed >= 5 && fiveMinuteTriggerCount == 0 {
            fiveMinuteTriggerCount = 1
            showFiveMinuteWarning = true
        } else if elapsed >= 10 && fiveMinuteTriggerCount == 1 {
            fiveMinuteTriggerCount = 2
            showFiveMinuteWarning = true
        } else if elapsed >= 15 && fiveMinuteTriggerCount == 2 {
            fiveMinuteTriggerCount = 3
            showFiveMinuteWarning = true
        }
    }
}

// MARK: — Profile Draft

@Observable
@MainActor
class ProfileDraft {
    var username: String = ""
    var age: Int = 25
    var gender: Gender = .preferNotSay
    var heightCm: Double = 170
    var weightKg: Double = 70
    var heightImperial: Bool = false
    var weightImperial: Bool = false
    var occupation: Occupation? = nil
    var relationship: RelationshipStatus? = nil
    var activity: ActivityLevel? = nil
    var notificationIntensity: NotificationIntensity = .honest
    var psychAnswers: [Int] = Array(repeating: 3, count: 8)
    var language: AppLanguage = .english

    var archetype: PsychArchetype {
        PsychArchetype.compute(from: psychAnswers)
    }

    func apply(to profile: UserProfile) {
        profile.username = username
        profile.age = age
        profile.gender = gender
        profile.heightCm = heightCm
        profile.weightKg = weightKg
        profile.occupation = occupation ?? .complicated
        profile.relationship = relationship ?? .single
        profile.activity = activity ?? .sometimes
        profile.notificationIntensity = notificationIntensity
        profile.psychAnswers = psychAnswers
        profile.archetype = archetype
        profile.language = language
        profile.hasCompletedProfile = true
    }
}
