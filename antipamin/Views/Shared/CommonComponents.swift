import SwiftUI

// MARK: — Progress Bar (onboarding / profile creation)

struct ShameProgressBar: View {
    let current: Int
    let total: Int

    var progress: Double { Double(current) / Double(total) }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(Color.shameCardAlt)
                    .frame(height: 6)
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(AppColors.shameGradient)
                    .frame(width: geo.size.width * progress, height: 6)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8), value: current)
            }
        }
        .frame(height: 6)
    }
}

// MARK: — Sarcastic Loading View

struct SarcasticLoadingView: View {
    let message: String
    @State private var dots: String = ""
    @State private var timer: Timer? = nil

    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .tint(.shamePrimary)
                .scaleEffect(1.4)
            Text(message + dots)
                .font(AppFonts.body())
                .foregroundColor(.shameSubtext)
                .animation(.none, value: dots)
        }
        .onAppear {
            timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
                dots = dots.count < 3 ? dots + "." : ""
            }
        }
        .onDisappear { timer?.invalidate() }
    }
}

// MARK: — Sarcastic Empty State

struct SarcasticEmptyState: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 12) {
            Text(icon)
                .font(.system(size: 48))
            Text(title)
                .font(AppFonts.headline())
                .foregroundColor(.shameText)
                .multilineTextAlignment(.center)
            Text(subtitle)
                .font(AppFonts.caption())
                .foregroundColor(.shameSubtext)
                .multilineTextAlignment(.center)
        }
        .padding(32)
    }
}

// MARK: — Stat Card

struct StatCard: View {
    let label: String
    let value: String
    let subtitle: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label.uppercased())
                .font(AppFonts.fine())
                .foregroundColor(.shameSubtext)
                .tracking(1.5)

            Text(value)
                .font(AppFonts.display(36))
                .foregroundColor(color)
                .minimumScaleFactor(0.6)
                .lineLimit(1)

            Text(subtitle)
                .font(AppFonts.caption())
                .foregroundColor(.shameSubtext)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .shameCard()
    }
}

// MARK: — Section Header

struct ShameSectionHeader: View {
    let title: String

    var body: some View {
        Text(title.uppercased())
            .font(AppFonts.fine())
            .foregroundColor(.shameSubtext)
            .tracking(2)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
    }
}

// MARK: — Selection Chip

struct SelectionChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppFonts.body(15))
                .foregroundColor(isSelected ? .white : .shameSubtext)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(isSelected ? Color.shamePrimary : Color.shameCard)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(isSelected ? Color.shamePrimary : Color.shameCardAlt, lineWidth: 1)
                )
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: — Likert Scale (1-5)

struct LikertScale: View {
    @Binding var value: Int
    var labels: (String, String) = ("Strongly disagree", "Strongly agree")

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                ForEach(1...5, id: \.self) { n in
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                            value = n
                        }
                    } label: {
                        ZStack {
                            Circle()
                                .fill(value == n ? Color.shamePrimary : Color.shameCard)
                                .frame(width: 48, height: 48)
                                .overlay(
                                    Circle().stroke(
                                        value == n ? Color.shamePrimary : Color.shameCardAlt,
                                        lineWidth: 2
                                    )
                                )
                            Text("\(n)")
                                .font(AppFonts.headline(17))
                                .foregroundColor(value == n ? .white : .shameSubtext)
                        }
                    }
                    .scaleEffect(value == n ? 1.1 : 1.0)
                    .animation(.spring(response: 0.3), value: value)
                    if n < 5 { Spacer() }
                }
            }
            HStack {
                Text(labels.0)
                    .font(AppFonts.fine())
                    .foregroundColor(.shameSubtext)
                Spacer()
                Text(labels.1)
                    .font(AppFonts.fine())
                    .foregroundColor(.shameSubtext)
            }
        }
    }
}

// MARK: — Norm Reaction Toast

struct NormReactionToast: View {
    let message: String
    @Binding var isVisible: Bool

    var body: some View {
        if isVisible {
            HStack(spacing: 12) {
                NormView(mood: .judging, scale: 0.5)
                    .frame(width: 40, height: 45)
                Text(message)
                    .font(AppFonts.caption())
                    .foregroundColor(.shameText)
                    .multilineTextAlignment(.leading)
                Spacer()
            }
            .padding(14)
            .background(Color.shameCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: .black.opacity(0.4), radius: 12)
            .padding(.horizontal, 20)
            .transition(.asymmetric(
                insertion: .move(edge: .top).combined(with: .opacity),
                removal: .move(edge: .top).combined(with: .opacity)
            ))
        }
    }
}

// MARK: — Confetti (gray, not colorful — as specified)

struct GrayConfettiView: View {
    @State private var particles: [ConfettiParticle] = []

    var body: some View {
        ZStack {
            ForEach(particles) { p in
                RoundedRectangle(cornerRadius: 2)
                    .fill(p.color)
                    .frame(width: p.size, height: p.size * 0.4)
                    .rotationEffect(.degrees(p.rotation))
                    .position(x: p.x, y: p.y)
                    .opacity(p.opacity)
            }
        }
        .ignoresSafeArea()
        .onAppear { spawnConfetti() }
    }

    private func spawnConfetti() {
        let grays: [Color] = [
            Color(hex: "#8E8E93"), Color(hex: "#636366"), Color(hex: "#48484A"),
            Color(hex: "#AEAEB2"), Color(hex: "#C7C7CC")
        ]
        for _ in 0..<60 {
            let particle = ConfettiParticle(
                x: CGFloat.random(in: 0...UIScreen.main.bounds.width),
                y: CGFloat.random(in: -50...0),
                size: CGFloat.random(in: 8...16),
                rotation: Double.random(in: 0...360),
                color: grays.randomElement() ?? .gray,
                opacity: Double.random(in: 0.6...1.0)
            )
            particles.append(particle)
        }
        withAnimation(.easeIn(duration: 1.5)) {
            for i in particles.indices {
                particles[i].y = UIScreen.main.bounds.height + 50
                particles[i].rotation += Double.random(in: 180...540)
                particles[i].opacity = 0
            }
        }
    }
}

struct ConfettiParticle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var rotation: Double
    var color: Color
    var opacity: Double
}
