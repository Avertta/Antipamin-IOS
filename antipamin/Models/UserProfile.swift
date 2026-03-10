import Foundation
import SwiftData

// MARK: — Enums

enum Gender: String, Codable, CaseIterable {
    case man          = "Man"
    case woman        = "Woman"
    case nonBinary    = "Non-binary"
    case preferNotSay = "Prefer not to say"

    var displayName: String { rawValue }
}

enum Occupation: String, Codable, CaseIterable {
    case student      = "Student"
    case whiteCollar  = "White Collar"
    case blueCollar   = "Blue Collar"
    case stayAtHome   = "Stay-at-home parent"
    case freelancer   = "Freelancer"
    case entrepreneur = "Entrepreneur/Startup"
    case creative     = "Creative"
    case healthcare   = "Healthcare worker"
    case retail       = "Retail/Service"
    case unemployed   = "Currently unemployed"
    case retired      = "Retired"
    case complicated  = "It's complicated"

    var icon: String {
        switch self {
        case .student:      return "🎓"
        case .whiteCollar:  return "💼"
        case .blueCollar:   return "🔧"
        case .stayAtHome:   return "🏠"
        case .freelancer:   return "💻"
        case .entrepreneur: return "🚀"
        case .creative:     return "🎨"
        case .healthcare:   return "🏥"
        case .retail:       return "🛒"
        case .unemployed:   return "📦"
        case .retired:      return "👴"
        case .complicated:  return "🤷"
        }
    }

    var displayName: String { "\(icon) \(rawValue)" }
}

enum RelationshipStatus: String, Codable, CaseIterable {
    case single        = "Single"
    case inRelationship = "In a relationship"
    case married       = "Married"
    case divorced      = "Divorced"
    case complicated   = "It's complicated"
    case widowed       = "Widowed"

    var displayName: String { rawValue }

    var normReaction: String {
        switch self {
        case .single:        return "So no one is waiting for you. Just the phone."
        case .inRelationship: return "Does your partner know how much time you spend on this?"
        case .married:       return "Commitment issues — except with your phone."
        case .divorced:      return "Not judging. Well. A little."
        case .complicated:   return "Your relationship with your phone, at least, is simple."
        case .widowed:       return "I'm sorry. Also: maybe less phone time would help. Gently."
        }
    }
}

enum ActivityLevel: String, Codable, CaseIterable {
    case never     = "Never"
    case rarely    = "Rarely"
    case sometimes = "Sometimes"
    case regularly = "Regularly"
    case athlete   = "I'm basically an athlete"

    var displayName: String { rawValue }

    var icon: String {
        switch self {
        case .never:     return "🛋️"
        case .rarely:    return "🚶"
        case .sometimes: return "🏃"
        case .regularly: return "💪"
        case .athlete:   return "🏅"
        }
    }

    var sarcasticDescription: String {
        switch self {
        case .never:     return "The couch is your natural habitat."
        case .rarely:    return "Occasionally vertical. Progress."
        case .sometimes: return "Inconsistency is a lifestyle, apparently."
        case .regularly: return "This makes the phone time sadder, somehow."
        case .athlete:   return "Yet here you are. On your phone."
        }
    }

    var normReaction: String { sarcasticDescription }
}

enum NotificationIntensity: String, Codable, CaseIterable {
    case gentle    = "Gentle Reminders"
    case honest    = "Honest Feedback"
    case ruthless  = "Absolutely Ruthless"

    var displayName: String { rawValue }

    var icon: String { "🔔" }

    var description: String {
        "All three options are identical. Reality doesn't have a difficulty setting. You're welcome."
    }
}

enum PsychArchetype: String, Codable, CaseIterable {
    case zombie   = "The Zombie"
    case anxious  = "The Anxious One"
    case avoider  = "The Avoider"
    case fomo     = "The FOMO Victim"
    case denier   = "The Denier"

    var icon: String {
        switch self {
        case .zombie:  return "🧟"
        case .anxious: return "😨"
        case .avoider: return "🥱"
        case .fomo:    return "📢"
        case .denier:  return "🤓"
        }
    }

    var roast: String {
        switch self {
        case .zombie:
            return "You don't really choose to pick up your phone. Your hand just... does. You're a passenger in your own life, and your phone is the driver. The good news: awareness is the first step. The bad news: you've been 'aware' for years. How's that going?"
        case .anxious:
            return "The phone isn't entertainment for you — it's a security blanket. Remove it and something nameless starts crawling up your chest. This is a normal response to an abnormal situation. The phone industry is very good at its job. Unfortunately."
        case .avoider:
            return "There's something you're not dealing with. There always is. And instead of dealing with it, you've found an infinitely scrollable distraction. The scroll doesn't end. Neither does the thing you're avoiding. One of those is fixable."
        case .fomo:
            return "The fear of missing out keeps you checking, posting, refreshing. But here's the thing: most of what you're afraid of missing isn't happening either. Everyone's performing a life. You're watching the performance instead of living one."
        case .denier:
            return "You probably said 'I don't even use my phone that much' at least once this week. You installed this app anyway. That gap between what we believe about ourselves and what's actually true is where growth lives — or at least where the embarrassing data lives."
        }
    }

    var name: String { rawValue }
    var roastText: String { roast }

    var shortDescription: String {
        switch self {
        case .zombie:  return "Automatic, unconscious usage"
        case .anxious: return "Fear-based dependency"
        case .avoider: return "Using phone to escape reality"
        case .fomo:    return "Social validation seeker"
        case .denier:  return "\"I don't even use my phone that much\""
        }
    }

    static func compute(from answers: [Int]) -> PsychArchetype {
        // answers[0..7] for PSY-1..PSY-8, scored 1-5
        guard answers.count == 8 else { return .denier }

        let automaticity  = answers[7]                      // PSY-8
        let anxiety       = answers[1]                      // PSY-2
        let avoidance     = answers[3]                      // PSY-4
        let fomo          = answers[5]                      // PSY-6
        let awareness     = 6 - answers[0]                  // PSY-1 inverted (disagree = unaware)

        let scores: [(PsychArchetype, Int)] = [
            (.zombie,   automaticity + (6 - awareness)),
            (.anxious,  anxiety + answers[6]),              // PSY-7 social anxiety
            (.avoider,  avoidance + answers[4]),            // PSY-5 time blindness
            (.fomo,     fomo + answers[2]),                 // PSY-3 morning dependency
            (.denier,   awareness + (6 - avoidance))
        ]
        return scores.max(by: { $0.1 < $1.1 })?.0 ?? .denier
    }
}

enum AppLanguage: String, Codable, CaseIterable {
    case english = "en"
    case german  = "de"
    case spanish = "es"
    case turkish = "tr"
    case russian = "ru"

    var displayName: String {
        switch self {
        case .english: return "English"
        case .german:  return "Deutsch"
        case .spanish: return "Español"
        case .turkish: return "Türkçe"
        case .russian: return "Русский"
        }
    }

    var flag: String {
        switch self {
        case .english: return "🇺🇸"
        case .german:  return "🇩🇪"
        case .spanish: return "🇪🇸"
        case .turkish: return "🇹🇷"
        case .russian: return "🇷🇺"
        }
    }
}

// MARK: — SwiftData Model

@Model
final class UserProfile {
    var id: UUID
    var username: String
    var age: Int
    var genderRaw: String
    var heightCm: Double
    var weightKg: Double
    var occupationRaw: String
    var relationshipRaw: String
    var activityRaw: String
    var notificationIntensityRaw: String
    var psychAnswers: [Int]
    var archetypeRaw: String
    var languageRaw: String
    var dailyGoalMinutes: Int
    var hasCompletedOnboarding: Bool
    var hasCompletedProfile: Bool
    var hasGrantedScreenTime: Bool
    var hasGrantedNotifications: Bool
    var privacyConsentGiven: Bool
    var createdAt: Date
    var quietHoursStart: Int   // hour 0-23
    var quietHoursEnd: Int
    var notificationsPerDay: Int
    var isSupporterIAP: Bool

    init() {
        self.id = UUID()
        self.username = ""
        self.age = 0
        self.genderRaw = Gender.preferNotSay.rawValue
        self.heightCm = 170
        self.weightKg = 70
        self.occupationRaw = Occupation.complicated.rawValue
        self.relationshipRaw = RelationshipStatus.single.rawValue
        self.activityRaw = ActivityLevel.sometimes.rawValue
        self.notificationIntensityRaw = NotificationIntensity.honest.rawValue
        self.psychAnswers = []
        self.archetypeRaw = PsychArchetype.denier.rawValue
        self.languageRaw = AppLanguage.english.rawValue
        self.dailyGoalMinutes = 60
        self.hasCompletedOnboarding = false
        self.hasCompletedProfile = false
        self.hasGrantedScreenTime = false
        self.hasGrantedNotifications = false
        self.privacyConsentGiven = false
        self.createdAt = Date()
        self.quietHoursStart = 22
        self.quietHoursEnd = 8
        self.notificationsPerDay = 5
        self.isSupporterIAP = false
    }

    var gender: Gender {
        get { Gender(rawValue: genderRaw) ?? .preferNotSay }
        set { genderRaw = newValue.rawValue }
    }
    var occupation: Occupation {
        get { Occupation(rawValue: occupationRaw) ?? .complicated }
        set { occupationRaw = newValue.rawValue }
    }
    var relationship: RelationshipStatus {
        get { RelationshipStatus(rawValue: relationshipRaw) ?? .single }
        set { relationshipRaw = newValue.rawValue }
    }
    var activity: ActivityLevel {
        get { ActivityLevel(rawValue: activityRaw) ?? .sometimes }
        set { activityRaw = newValue.rawValue }
    }
    var notificationIntensity: NotificationIntensity {
        get { NotificationIntensity(rawValue: notificationIntensityRaw) ?? .honest }
        set { notificationIntensityRaw = newValue.rawValue }
    }
    var archetype: PsychArchetype {
        get { PsychArchetype(rawValue: archetypeRaw) ?? .denier }
        set { archetypeRaw = newValue.rawValue }
    }
    var language: AppLanguage {
        get { AppLanguage(rawValue: languageRaw) ?? .english }
        set { languageRaw = newValue.rawValue }
    }

    var bmiValue: Double {
        let hm = heightCm / 100
        return weightKg / (hm * hm)
    }

    var ageGroup: String {
        switch age {
        case ..<18:  return "Put the phone down and go touch grass. Immediately."
        case 18...25: return "Peak years. Wasted."
        case 26...35: return "Ah. The quarter-life crisis demographic."
        case 36...50: return "You know better. That's what makes this sad."
        default:      return "Sir/Ma'am. Please."
        }
    }
}
