import Foundation

// Screen Time Service
// Wraps Apple's FamilyControls / DeviceActivity framework.
//
// IMPORTANT: FamilyControls requires the entitlement:
//   "com.apple.developer.family-controls"
//   Request at: https://developer.apple.com/contact/request/family-controls-distribution
//
// Until then, this service uses mock data — the full UI works identically.

final class ScreenTimeService: @unchecked Sendable {
    static let shared = ScreenTimeService()
    private init() {}

    private(set) var isAuthorized: Bool = false

    // MARK: — Authorization

    func requestAuthorization(completion: @escaping @Sendable (Bool) -> Void) {
        // Real implementation (after entitlement approval):
        //   import FamilyControls
        //   AuthorizationCenter.shared.requestAuthorization { result in
        //       switch result {
        //       case .success: completion(true)
        //       case .failure: completion(false)
        //       }
        //   }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [self] in
            self.isAuthorized = true
            completion(true)
        }
    }

    // MARK: — Usage Data

    func fetchWeeklyUsage(days: Int = 7, completion: @escaping @Sendable ([DailyUsageSnapshot]) -> Void) {
        completion(generateMockData(days: days))
    }

    func fetchTodayMetrics(completion: @escaping @Sendable (Int, Int) -> Void) {
        let minutes = Int.random(in: 60...360)
        let pickups = Int.random(in: 40...120)
        completion(minutes, pickups)
    }

    // MARK: — Mock Data

    func generateMockData(days: Int = 7) -> [DailyUsageSnapshot] {
        let calendar = Calendar.current
        let now = Date()
        var snapshots: [DailyUsageSnapshot] = []

        for dayOffset in (0..<days).reversed() {
            guard let day = calendar.date(byAdding: .day, value: -dayOffset, to: now) else { continue }
            let weekday = calendar.component(.weekday, from: day)
            let isWeekend = weekday == 1 || weekday == 7
            let baseMins = isWeekend ? Int.random(in: 240...480) : Int.random(in: 150...360)

            var hourly = Array(repeating: 0, count: 24)
            for h in 0..<24 {
                switch h {
                case 0...5:   hourly[h] = Int.random(in: 0...5)
                case 6...8:   hourly[h] = Int.random(in: 5...20)
                case 9...11:  hourly[h] = Int.random(in: 10...30)
                case 12...13: hourly[h] = Int.random(in: 15...35)
                case 14...17: hourly[h] = Int.random(in: 10...25)
                case 18...20: hourly[h] = Int.random(in: 20...50)
                case 21...22: hourly[h] = Int.random(in: 25...60)
                case 23:      hourly[h] = Int.random(in: 10...30)
                default:      hourly[h] = 0
                }
            }

            snapshots.append(DailyUsageSnapshot(
                date: day,
                totalMinutes: baseMins,
                pickupCount: Int.random(in: 60...150),
                hourlyMinutes: hourly,
                categoryMinutes: [
                    "Social Media":   Int.random(in: 60...Int(Double(baseMins) * 0.55)),
                    "Entertainment":  Int.random(in: 20...80),
                    "Productivity":   Int.random(in: 5...40),
                    "Other":          Int.random(in: 10...30)
                ]
            ))
        }
        return snapshots
    }
}

struct DailyUsageSnapshot: Sendable {
    let date: Date
    let totalMinutes: Int
    let pickupCount: Int
    let hourlyMinutes: [Int]
    let categoryMinutes: [String: Int]
}
