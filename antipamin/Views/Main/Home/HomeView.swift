import SwiftUI
import SwiftData
import Charts

struct HomeView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context
    @Query(sort: \DailyUsageRecord.date, order: .reverse) private var records: [DailyUsageRecord]
    @Query private var profiles: [UserProfile]

    @State private var normMood: NormMood = .idle
    @State private var normSubtitle: String = ""
    @State private var appeared: Bool = false

    private var today: DailyUsageRecord? { records.first }
    private var profile: UserProfile? { profiles.first }

    private var todayMinutes: Int { (today?.totalMinutes ?? 0) > 0 ? today!.totalMinutes : appState.todayMinutes }
    private var todayPickups: Int { (today?.pickupCount ?? 0) > 0 ? today!.pickupCount : appState.todayPickups }
    private var todayHourly: [Int] { today?.hourlyMinutes ?? Array(repeating: 0, count: 24) }
    private var todayPeakHour: Int { today?.peakHour ?? 0 }

    var body: some View {
        ZStack {
            AppColors.gradient.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(greeting)
                                .font(AppFonts.fine())
                                .foregroundColor(.shameSubtext)
                                .tracking(1.5)
                                .textCase(.uppercase)
                            Text(profile?.username.isEmpty == false ? profile!.username : "You")
                                .font(AppFonts.display(28))
                                .foregroundColor(.shameText)
                        }
                        Spacer()
                        // Norm up top, watching you
                        NormView(mood: normMood, scale: 1.2)
                            .frame(width: 96, height: 108)
                            .onTapGesture { normPoked() }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 60)

                    // CARD 1 — Today's Damage
                    TodaysDamageCard(minutes: todayMinutes, normMood: $normMood)
                        .padding(.horizontal, 24)

                    // CARD 2 — Pickups
                    PickupsCard(pickups: todayPickups)
                        .padding(.horizontal, 24)

                    // CARD 3 — Streak
                    StreakCard(streak: appState.currentStreak)
                        .padding(.horizontal, 24)

                    // CARD 4 — Peak Hours
                    PeakHoursCard(hourlyMinutes: todayHourly, peakHour: todayPeakHour)
                        .padding(.horizontal, 24)

                    // Bottom padding for tab bar
                    Color.clear.frame(height: 100)
                }
            }
        }
        .onAppear {
            updateNormMood()
            withAnimation(.easeOut(duration: 0.3).delay(0.1)) { appeared = true }
            // Seed mock data if no records
            if records.isEmpty { seedMockData() }
            appState.todayMinutes = todayMinutes
        }
    }

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        switch h {
        case 5...11: return "Good morning"
        case 12...16: return "Good afternoon"
        case 17...20: return "Good evening"
        default:     return "Still awake"
        }
    }

    private func updateNormMood() {
        let mins = todayMinutes
        withAnimation(.spring(response: 0.5)) {
            if mins < 60 {
                normMood = .grudging
                normSubtitle = "Under an hour. Grudging acknowledgment unlocked."
            } else if mins < 180 {
                normMood = .idle
                normSubtitle = "Average. Which is another word for mediocre."
            } else if mins < 300 {
                normMood = .disappointed
                normSubtitle = "Getting uncomfortable to look at."
            } else {
                normMood = .judging
                normSubtitle = "Norm has seen things today. So many things."
            }
        }
    }

    private func normPoked() {
        let reactions: [NormMood] = [.judging, .shrug, .disappointed, .horrified]
        normMood = reactions.randomElement() ?? .idle
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            updateNormMood()
        }
    }

    private func seedMockData() {
        let calendar = Calendar.current
        let now = Date()
        for dayOffset in (0..<7).reversed() {
            guard let day = calendar.date(byAdding: .day, value: -dayOffset, to: now) else { continue }
            let record = DailyUsageRecord(
                date: day,
                totalMinutes: Int.random(in: 120...420),
                pickupCount: Int.random(in: 40...120)
            )
            // Random hourly distribution (heavier in evening)
            var hourly = Array(repeating: 0, count: 24)
            for h in 0..<24 {
                let weight = h >= 19 && h <= 23 ? 3 : (h >= 9 && h <= 17 ? 2 : 1)
                hourly[h] = Int.random(in: 0...(10 * weight))
            }
            record.hourlyMinutes = hourly
            record.categoryMinutes = [
                "Social Media": Int.random(in: 40...180),
                "Entertainment": Int.random(in: 20...90),
                "Productivity": Int.random(in: 10...40),
                "Other": Int.random(in: 10...30)
            ]
            context.insert(record)
        }
        try? context.save()

        // Compute streak
        appState.currentStreak = computeStreak()
        appState.todayMinutes = records.first?.totalMinutes ?? 0
    }

    private func computeStreak() -> Int {
        guard records.count >= 2 else { return 0 }
        var streak = 0
        for i in 1..<records.count {
            if records[i - 1].totalMinutes < records[i].totalMinutes {
                streak += 1
            } else {
                break
            }
        }
        return streak
    }
}

// MARK: — Today's Damage Card

struct TodaysDamageCard: View {
    let minutes: Int
    @Binding var normMood: NormMood

    private var hours: Int { minutes / 60 }
    private var mins: Int { minutes % 60 }
    private var displayText: String {
        hours > 0 ? "\(hours)h \(mins)m" : "\(mins)m"
    }

    private var shameColor: Color {
        if minutes < 60   { return .shameAccent }
        if minutes < 180  { return .shameSecondary }
        return .shamePrimary
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(String(localized: "home.damage.label").uppercased())
                    .font(AppFonts.fine())
                    .foregroundColor(.shameSubtext)
                    .tracking(1.5)
                Spacer()
                Image(systemName: "clock.fill")
                    .foregroundColor(shameColor.opacity(0.7))
            }

            HStack(alignment: .bottom, spacing: 0) {
                Text(displayText)
                    .font(AppFonts.display(52))
                    .foregroundColor(shameColor)
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.5), value: minutes)
            }

            Text(String(localized: "home.damage.subtitle"))
                .font(AppFonts.caption())
                .foregroundColor(.shameSubtext)
        }
        .padding(20)
        .shameCard()
    }
}

// MARK: — Pickups Card

struct PickupsCard: View {
    let pickups: Int

    private var intervalDescription: String {
        guard pickups > 0 else { return "No data yet. Suspicious." }
        let wakeMinutes = 960
        let interval = wakeMinutes / max(pickups, 1)
        return "That's once every \(interval) minutes. You okay?"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(String(localized: "home.pickups.label").uppercased())
                .font(AppFonts.fine())
                .foregroundColor(.shameSubtext)
                .tracking(1.5)

            HStack(alignment: .bottom, spacing: 6) {
                Text("\(pickups)")
                    .font(AppFonts.display(52))
                    .foregroundColor(.shameSecondary)
                    .contentTransition(.numericText())
                Text(String(localized: "home.pickups.times"))
                    .font(AppFonts.body())
                    .foregroundColor(.shameSubtext)
                    .padding(.bottom, 10)
            }

            Text(intervalDescription)
                .font(AppFonts.caption())
                .foregroundColor(.shameSubtext)
        }
        .padding(20)
        .shameCard()
    }
}

// MARK: — Streak Card

struct StreakCard: View {
    let streak: Int

    // Plant growth: 0=dead, 1-3=sprout, 4-7=growing, 8+=thriving
    private var plantStage: Int {
        if streak == 0 { return 0 }
        if streak < 4  { return 1 }
        if streak < 8  { return 2 }
        return 3
    }

    private var plantEmoji: String {
        switch plantStage {
        case 0:  return "🪨"
        case 1:  return "🌱"
        case 2:  return "🌿"
        default: return "🌳"
        }
    }

    var body: some View {
        HStack(spacing: 16) {
            Text(plantEmoji)
                .font(.system(size: 40))
                .animation(.spring(response: 0.4), value: plantStage)

            VStack(alignment: .leading, spacing: 4) {
                Text("\(streak) \(streak == 1 ? "day" : "days") improving")
                    .font(AppFonts.headline())
                    .foregroundColor(streak > 0 ? .shameAccent : .shamePrimary)

                Text(streak == 0
                     ? String(localized: "home.streak.zero")
                     : String(localized: "home.streak.nonzero"))
                    .font(AppFonts.caption())
                    .foregroundColor(.shameSubtext)
            }
            Spacer()
        }
        .padding(20)
        .shameCard()
    }
}

// MARK: — Peak Hours Card (mini bar chart)

struct PeakHoursCard: View {
    let hourlyMinutes: [Int]
    let peakHour: Int

    private var safeHourly: [Int] {
        hourlyMinutes.count == 24 ? hourlyMinutes : Array(repeating: 0, count: 24)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(String(localized: "home.peakhours.label").uppercased())
                    .font(AppFonts.fine())
                    .foregroundColor(.shameSubtext)
                    .tracking(1.5)
                Spacer()
            }

            // Mini horizontal bar chart (24 bars)
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(0..<24, id: \.self) { h in
                    let val = safeHourly[h]
                    let maxVal = safeHourly.max() ?? 1
                    let normalized = maxVal > 0 ? CGFloat(val) / CGFloat(maxVal) : 0

                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(h == peakHour ? Color.shamePrimary : barColor(for: normalized))
                        .frame(height: max(4, 40 * normalized))
                        .animation(.spring(response: 0.4, dampingFraction: 0.7).delay(Double(h) * 0.01), value: val)
                }
            }
            .frame(height: 44)

            // Peak hour call-out
            Text(sarcasticPeakComment(for: peakHour))
                .font(AppFonts.caption())
                .foregroundColor(.shameSubtext)
        }
        .padding(20)
        .shameCard()
    }

    private func sarcasticPeakComment(for h: Int) -> String {
        switch h {
        case 0...5:   return "Ah yes. \(peakHour > 12 ? "\(peakHour - 12)am" : "\(peakHour)am"). Truly the hour of regret."
        case 6...8:   return "Good morning. Your phone says good morning too. It's been waiting."
        case 9...11:  return "Peak productivity hours. Used productively."
        case 12...13: return "Lunch break. Your food got cold. The feed did not."
        case 14...17: return "The afternoon slump is real. Your phone knows this."
        case 18...20: return "Evening. Theoretically family time. Apparently not."
        case 21...22: return "Ah yes. \(peakHour > 12 ? "\(peakHour - 12)pm" : "\(peakHour)pm"). Classic."
        default:      return "It's past midnight. The content will still be here tomorrow."
        }
    }

    private func barColor(for normalized: CGFloat) -> Color {
        if normalized > 0.7 { return Color.shamePrimary.opacity(0.7) }
        if normalized > 0.4 { return Color.shameSecondary.opacity(0.6) }
        return Color.shameCardAlt
    }
}
