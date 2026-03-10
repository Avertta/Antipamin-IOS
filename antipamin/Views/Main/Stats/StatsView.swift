import SwiftUI
import SwiftData
import Charts

struct StatsView: View {
    @Query(sort: \DailyUsageRecord.date, order: .reverse) private var records: [DailyUsageRecord]

    @State private var selectedDay: DailyUsageRecord? = nil
    @State private var selectedTab: Int = 0

    private var last7: [DailyUsageRecord] { Array(records.prefix(7).reversed()) }
    private var last7TotalMinutes: [Int] { last7.map(\.totalMinutes) }

    var body: some View {
        ZStack {
            AppColors.gradient.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(String(localized: "stats.title"))
                                .font(AppFonts.display(32))
                                .foregroundColor(.shameText)
                            Text(String(localized: "stats.subtitle"))
                                .font(AppFonts.caption())
                                .foregroundColor(.shameSubtext)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 60)

                    // 1. Daily 7-day bar chart
                    WeeklyUsageChart(records: last7, selectedDay: $selectedDay)
                        .padding(.horizontal, 24)

                    // Detail view when day tapped
                    if let day = selectedDay {
                        DayBreakdownView(record: day)
                            .padding(.horizontal, 24)
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    // 2. Hourly heatmap
                    HourlyHeatmapChart(records: last7)
                        .padding(.horizontal, 24)

                    // 3. Pickup frequency trend
                    PickupTrendChart(records: last7)
                        .padding(.horizontal, 24)

                    // 4. App category donut
                    if let latest = records.first {
                        CategoryDonutChart(record: latest)
                            .padding(.horizontal, 24)
                    }

                    // 5. Weekly comparison
                    WeeklyComparisonView(records: records)
                        .padding(.horizontal, 24)

                    // 6. Unlocks sparkline
                    UnlocksSparkline(records: last7)
                        .padding(.horizontal, 24)

                    Color.clear.frame(height: 100)
                }
            }
        }
    }
}

// MARK: — 1. Weekly Usage Bar Chart

struct WeeklyUsageChart: View {
    let records: [DailyUsageRecord]
    @Binding var selectedDay: DailyUsageRecord?

    private let dayLabels = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ShameSectionHeader(title: String(localized: "stats.weekly.title"))

            Chart {
                ForEach(records.indices, id: \.self) { i in
                    let r = records[i]
                    let isSelected = selectedDay?.id == r.id
                    BarMark(
                        x: .value("Day", shortDayLabel(for: r.date)),
                        y: .value("Minutes of your life (gone)", r.totalMinutes)
                    )
                    .foregroundStyle(barColor(for: r, all: records).opacity(isSelected ? 1.0 : 0.8))
                    .cornerRadius(6)
                    .annotation(position: .top, alignment: .center) {
                        if isSelected {
                            Text(r.formattedDuration)
                                .font(AppFonts.fine())
                                .foregroundColor(.shameText)
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel().foregroundStyle(Color.shameSubtext)
                }
            }
            .chartYAxis {
                AxisMarks { v in
                    AxisValueLabel {
                        if let m = v.as(Int.self) {
                            Text("\(m / 60)h")
                                .font(AppFonts.fine())
                                .foregroundColor(.shameSubtext)
                        }
                    }
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(Color.shameCardAlt)
                }
            }
            .frame(height: 180)
            .chartOverlay { proxy in
                GeometryReader { geo in
                    Rectangle().fill(.clear).contentShape(Rectangle())
                        .gesture(DragGesture(minimumDistance: 0).onEnded { val in
                            if let dayLabel: String = proxy.value(atX: val.location.x),
                               let r = records.first(where: { shortDayLabel(for: $0.date) == dayLabel }) {
                                withAnimation(.spring(response: 0.3)) {
                                    selectedDay = selectedDay?.id == r.id ? nil : r
                                }
                            }
                        })
                }
            }

            Text(String(localized: "stats.weekly.note"))
                .font(AppFonts.fine())
                .foregroundColor(.shameSubtext)
        }
        .padding(20)
        .shameCard()
    }

    private func barColor(for record: DailyUsageRecord, all: [DailyUsageRecord]) -> Color {
        let maxMins = all.map(\.totalMinutes).max() ?? 1
        let ratio = Double(record.totalMinutes) / Double(maxMins)
        // Red → green as usage improves (lower is greener)
        if ratio < 0.4  { return .shameAccent }
        if ratio < 0.7  { return .shameSecondary }
        return .shamePrimary
    }

    private func shortDayLabel(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
}

// MARK: — Day Breakdown

struct DayBreakdownView: View {
    let record: DailyUsageRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            let date = record.date
            Text(date.formatted(.dateTime.weekday(.wide).month().day()))
                .font(AppFonts.headline())
                .foregroundColor(.shameText)

            HStack(spacing: 16) {
                StatPill(label: "Total", value: record.formattedDuration, color: .shamePrimary)
                StatPill(label: "Pickups", value: "\(record.pickupCount)", color: .shameSecondary)
                StatPill(label: "Peak", value: record.peakHourLabel, color: .shameAccent)
            }

            if !record.categoryMinutes.isEmpty {
                ForEach(record.categoryMinutes.sorted(by: { $0.value > $1.value }), id: \.key) { cat, mins in
                    HStack {
                        Text(cat)
                            .font(AppFonts.caption())
                            .foregroundColor(.shameSubtext)
                        Spacer()
                        Text("\(mins)m")
                            .font(AppFonts.caption())
                            .foregroundColor(.shameText)
                    }
                }
            }
        }
        .padding(16)
        .shameCard()
    }
}

struct StatPill: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(AppFonts.headline(16))
                .foregroundColor(color)
            Text(label.uppercased())
                .font(AppFonts.fine())
                .foregroundColor(.shameSubtext)
                .tracking(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

// MARK: — 2. Hourly Heatmap

struct HourlyHeatmapChart: View {
    let records: [DailyUsageRecord]

    private let dayLabels = ["M", "T", "W", "T", "F", "S", "S"]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ShameSectionHeader(title: String(localized: "stats.heatmap.title"))

            VStack(spacing: 2) {
                // Hour labels (every 4 hours)
                HStack(spacing: 0) {
                    Text("").frame(width: 16)
                    ForEach([0, 4, 8, 12, 16, 20], id: \.self) { h in
                        Text("\(h)")
                            .font(AppFonts.fine(9))
                            .foregroundColor(.shameSubtext)
                        Spacer()
                    }
                }

                ForEach(records.indices, id: \.self) { dayIdx in
                    HStack(spacing: 2) {
                        Text(dayAbbrev(for: records[dayIdx].date))
                            .font(AppFonts.fine(9))
                            .foregroundColor(.shameSubtext)
                            .frame(width: 14)

                        let hourly = records[dayIdx].hourlyMinutes.count == 24
                            ? records[dayIdx].hourlyMinutes
                            : Array(repeating: 0, count: 24)
                        let maxMins = hourly.max() ?? 1

                        ForEach(0..<24, id: \.self) { h in
                            let v = hourly[h]
                            let intensity = maxMins > 0 ? Double(v) / Double(maxMins) : 0
                            RoundedRectangle(cornerRadius: 2)
                                .fill(heatColor(intensity: intensity))
                                .frame(height: 14)
                                .overlay(
                                    intensity < 0.1
                                    ? Image(systemName: "checkmark")
                                        .font(.system(size: 6, weight: .bold))
                                        .foregroundColor(Color.shameAccent.opacity(0.5))
                                    : nil
                                )
                        }
                    }
                }
            }

            Text(sarcasticHeatmapComment)
                .font(AppFonts.fine())
                .foregroundColor(.shameSubtext)
                .italic()
        }
        .padding(20)
        .shameCard()
    }

    private func heatColor(intensity: Double) -> Color {
        if intensity < 0.05 { return Color.shameCardAlt.opacity(0.5) }
        if intensity < 0.3  { return Color.shameSecondary.opacity(0.3) }
        if intensity < 0.6  { return Color.shameSecondary.opacity(0.7) }
        return Color.shamePrimary.opacity(0.8 + intensity * 0.2)
    }

    private func dayAbbrev(for date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "E"
        return String(f.string(from: date).prefix(1))
    }

    private var sarcasticHeatmapComment: String {
        let freeCells = records.flatMap { r in
            r.hourlyMinutes.count == 24 ? r.hourlyMinutes.filter { $0 < 3 } : []
        }.count
        return "Your phone-free hours. All \(freeCells) of them."
    }
}

// MARK: — 3. Pickup Frequency Line Chart

struct PickupTrendChart: View {
    let records: [DailyUsageRecord]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ShameSectionHeader(title: String(localized: "stats.pickups.title"))

            Chart {
                ForEach(records.indices, id: \.self) { i in
                    let r = records[i]
                    LineMark(
                        x: .value("Day", r.date, unit: .day),
                        y: .value("Pickups", r.pickupCount)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(Color.shameSecondary)
                    .lineStyle(StrokeStyle(lineWidth: 3))

                    PointMark(
                        x: .value("Day", r.date, unit: .day),
                        y: .value("Pickups", r.pickupCount)
                    )
                    .foregroundStyle(Color.shameSecondary)

                    // Spike annotation
                    if i > 0 && r.pickupCount > records[i-1].pickupCount + 20 {
                        PointMark(
                            x: .value("Day", r.date, unit: .day),
                            y: .value("Pickups", r.pickupCount)
                        )
                        .annotation(position: .top) {
                            Text("Something happened\nhere, didn't it.")
                                .font(AppFonts.fine(9))
                                .foregroundColor(.shameSubtext)
                                .multilineTextAlignment(.center)
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                        .foregroundStyle(Color.shameSubtext)
                }
            }
            .chartYAxis {
                AxisMarks { v in
                    AxisValueLabel {
                        if let n = v.as(Int.self) {
                            Text("\(n)")
                                .font(AppFonts.fine())
                                .foregroundColor(.shameSubtext)
                        }
                    }
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(Color.shameCardAlt)
                }
            }
            .frame(height: 160)
        }
        .padding(20)
        .shameCard()
    }
}

// MARK: — 4. Category Donut Chart

struct CategoryDonutChart: View {
    let record: DailyUsageRecord

    private var categories: [(String, Int)] {
        record.categoryMinutes
            .sorted { $0.value > $1.value }
    }

    private func categoryColor(_ cat: String) -> Color {
        switch cat {
        case "Social Media":   return .shamePrimary
        case "Entertainment":  return .shameSecondary
        case "Productivity":   return .shameAccent
        default:               return Color(hex: "#636366")
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ShameSectionHeader(title: String(localized: "stats.categories.title"))

            HStack(spacing: 20) {
                // Donut
                ZStack {
                    Chart(categories, id: \.0) { cat, mins in
                        SectorMark(
                            angle: .value("Usage", mins),
                            innerRadius: .ratio(0.58),
                            angularInset: 2
                        )
                        .foregroundStyle(categoryColor(cat))
                        .cornerRadius(4)
                    }
                    .frame(width: 120, height: 120)

                    // Center label
                    VStack(spacing: 0) {
                        Text(record.formattedDuration)
                            .font(AppFonts.headline(14))
                            .foregroundColor(.shameText)
                        Text("total")
                            .font(AppFonts.fine())
                            .foregroundColor(.shameSubtext)
                    }
                }

                // Legend
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(categories, id: \.0) { cat, mins in
                        HStack(spacing: 8) {
                            Circle()
                                .fill(categoryColor(cat))
                                .frame(width: 8, height: 8)
                            Text(cat)
                                .font(AppFonts.caption(13))
                                .foregroundColor(.shameSubtext)
                            Spacer()
                            Text("\(mins)m")
                                .font(AppFonts.caption(13))
                                .foregroundColor(.shameText)
                        }
                    }
                }
            }

            // Sarcastic comment if social > 50%
            let total = categories.map(\.1).reduce(0, +)
            let socialMins = categories.first(where: { $0.0 == "Social Media" })?.1 ?? 0
            if total > 0 && Double(socialMins) / Double(total) > 0.5 {
                Text(String(localized: "stats.categories.social_dominant"))
                    .font(AppFonts.fine())
                    .foregroundColor(.shameSubtext)
                    .italic()
            }
        }
        .padding(20)
        .shameCard()
    }
}

// MARK: — 5. Weekly Comparison

struct WeeklyComparisonView: View {
    let records: [DailyUsageRecord]

    private var thisWeekTotal: Int {
        records.prefix(7).map(\.totalMinutes).reduce(0, +)
    }
    private var lastWeekTotal: Int {
        let slice = Array(records.dropFirst(7).prefix(7))
        return slice.map(\.totalMinutes).reduce(0, +)
    }
    private var delta: Int { thisWeekTotal - lastWeekTotal }
    private var improved: Bool { delta < 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ShameSectionHeader(title: String(localized: "stats.comparison.title"))

            HStack(spacing: 16) {
                WeekBlock(label: "This Week", minutes: thisWeekTotal, color: .shamePrimary)
                WeekBlock(label: "Last Week", minutes: lastWeekTotal, color: Color(hex: "#636366"))
            }

            HStack(spacing: 6) {
                Image(systemName: improved ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                    .foregroundColor(improved ? .shameAccent : .shamePrimary)
                Text(improved
                     ? "\(abs(delta))m less. Norm almost nodded."
                     : "\(abs(delta))m more. Well.")
                    .font(AppFonts.caption())
                    .foregroundColor(.shameSubtext)
            }
        }
        .padding(20)
        .shameCard()
    }
}

struct WeekBlock: View {
    let label: String
    let minutes: Int
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label.uppercased())
                .font(AppFonts.fine())
                .foregroundColor(.shameSubtext)
                .tracking(1)
            let h = minutes / 60
            let m = minutes % 60
            Text(h > 0 ? "\(h)h \(m)m" : "\(m)m")
                .font(AppFonts.display(26))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

// MARK: — 6. Unlocks Sparkline

struct UnlocksSparkline: View {
    let records: [DailyUsageRecord]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ShameSectionHeader(title: String(localized: "stats.unlocks.title"))

            Chart {
                ForEach(records.indices, id: \.self) { i in
                    AreaMark(
                        x: .value("Day", records[i].date, unit: .day),
                        y: .value("Unlocks", records[i].pickupCount)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.shamePrimary.opacity(0.4), Color.shamePrimary.opacity(0.05)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .interpolationMethod(.catmullRom)

                    LineMark(
                        x: .value("Day", records[i].date, unit: .day),
                        y: .value("Unlocks", records[i].pickupCount)
                    )
                    .foregroundStyle(Color.shamePrimary)
                    .lineStyle(StrokeStyle(lineWidth: 2))
                    .interpolationMethod(.catmullRom)
                }
            }
            .chartXAxis(.hidden)
            .chartYAxis(.hidden)
            .frame(height: 80)

            Text(String(localized: "stats.unlocks.note"))
                .font(AppFonts.fine())
                .foregroundColor(.shameSubtext)
                .italic()
        }
        .padding(20)
        .shameCard()
    }
}
