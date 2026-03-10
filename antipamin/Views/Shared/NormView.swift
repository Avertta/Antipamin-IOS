import SwiftUI

// NORM — The mascot. A tiny blob creature with bloodshot eyes permanently glued to a phone.
// He never smiles. He knows things.

enum NormMood {
    case idle         // staring at his phone, ignoring you
    case judging      // slow raised eyebrow, looks you up and down
    case horrified    // eyes wide, covering eyes dramatically
    case disappointed // slow nod of disappointment
    case breakdown    // shaking violently
    case grudging     // reluctant tiny nod upward — best he can do for praise
    case coveringEyes // arms crossed over his face
    case shrug        // lifts arms, drops them, returns to phone
    case walkOn       // walks onto screen from left
    case walkOff      // walks off screen to right
}

struct NormView: View {
    var mood: NormMood = .idle
    var scale: CGFloat = 1.0

    @State private var bodyWobble: CGFloat = 0
    @State private var eyeBlink: Bool = false
    @State private var phoneAngle: Double = 0
    @State private var armRaise: CGFloat = 0
    @State private var shakeTrigger: Bool = false
    @State private var shakeOffset: CGFloat = 0
    @State private var idleBob: CGFloat = 0
    @State private var eyebrowRaise: CGFloat = 0
    @State private var phoneGlowOpacity: Double = 0.4

    var body: some View {
        ZStack {
            NormBodyShape(wobble: bodyWobble)
                .fill(Color(hex: "#3A3A3C"))
                .frame(width: 80 * scale, height: 90 * scale)
                .overlay(
                    NormBodyShape(wobble: bodyWobble)
                        .stroke(Color(hex: "#555558"), lineWidth: 2)
                )

            // Eyes
            VStack(spacing: 4 * scale) {
                HStack(spacing: 16 * scale) {
                    BloodshotEye(blink: eyeBlink, mood: mood)
                        .frame(width: 18 * scale, height: 18 * scale)
                    BloodshotEye(blink: eyeBlink, mood: mood)
                        .frame(width: 18 * scale, height: 18 * scale)
                }
                .offset(y: -6 * scale + (mood == .judging ? -2 * scale : 0))

                // Norm's phone (always present unless covering eyes)
                if mood != .coveringEyes && mood != .walkOff {
                    NormPhoneView(scale: scale, mood: mood)
                        .rotationEffect(.degrees(phoneAngle))
                        .offset(y: 4 * scale)
                }
            }
            .offset(y: idleBob)

            // Arms based on mood
            NormArmsView(mood: mood, scale: scale, armRaise: armRaise)
        }
        .frame(width: 80 * scale, height: 90 * scale)
        .offset(x: shakeOffset, y: idleBob)
        .onAppear { startAnimations() }
        .onChange(of: mood) { _, newMood in applyMood(newMood) }
        .accessibilityLabel("Norm, the mascot, looking \(moodDescription)")
        .accessibilityHidden(false)
    }

    private var moodDescription: String {
        switch mood {
        case .idle: return "disinterested"
        case .judging: return "judgmental"
        case .horrified: return "horrified"
        case .disappointed: return "deeply disappointed"
        case .breakdown: return "distressed"
        case .grudging: return "grudgingly impressed"
        case .coveringEyes: return "covering his eyes"
        case .shrug: return "indifferent"
        case .walkOn, .walkOff: return "moving"
        }
    }

    private func startAnimations() {
        // Idle breathing bob
        withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
            idleBob = -4
        }
        // Phone glow pulse
        withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
            phoneGlowOpacity = 0.7
        }
        // Random blink
        scheduleNextBlink()
        applyMood(mood)
    }

    private func scheduleNextBlink() {
        let delay = Double.random(in: 2...5)
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            withAnimation(.easeInOut(duration: 0.12)) { eyeBlink = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                withAnimation(.easeInOut(duration: 0.12)) { eyeBlink = false }
                scheduleNextBlink()
            }
        }
    }

    private func applyMood(_ mood: NormMood) {
        switch mood {
        case .idle:
            withAnimation(.spring(response: 0.5)) { phoneAngle = 0; armRaise = 0; eyebrowRaise = 0 }
        case .judging:
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                eyebrowRaise = -8
                bodyWobble = 2
            }
        case .horrified:
            withAnimation(.spring(response: 0.3, dampingFraction: 0.4)) {
                armRaise = 1.0
                bodyWobble = 5
            }
        case .disappointed:
            withAnimation(.easeInOut(duration: 1.2)) {
                phoneAngle = 10
                eyebrowRaise = 4
            }
        case .breakdown:
            withAnimation(.linear(duration: 0.05).repeatCount(20)) {
                shakeOffset = CGFloat.random(in: -8...8)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                withAnimation { shakeOffset = 0 }
            }
        case .grudging:
            withAnimation(.spring(response: 0.6, dampingFraction: 0.5)) {
                eyebrowRaise = -3
                armRaise = 0.3
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.spring(response: 0.4)) { armRaise = 0; eyebrowRaise = 0 }
            }
        case .coveringEyes:
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                armRaise = 1.0
            }
        case .shrug:
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { armRaise = 0.6 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                withAnimation(.spring(response: 0.4)) { armRaise = 0 }
            }
        case .walkOn, .walkOff:
            break
        }
    }
}

// MARK: — Body Shape

struct NormBodyShape: Shape {
    var wobble: CGFloat

    var animatableData: CGFloat { get { wobble } set { wobble = newValue } }

    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        return Path { p in
            p.move(to: CGPoint(x: w * 0.5, y: 0))
            p.addCurve(
                to: CGPoint(x: w, y: h * 0.4),
                control1: CGPoint(x: w * (0.85 + wobble * 0.01), y: 0),
                control2: CGPoint(x: w, y: h * 0.15)
            )
            p.addCurve(
                to: CGPoint(x: w * 0.7, y: h),
                control1: CGPoint(x: w, y: h * 0.7),
                control2: CGPoint(x: w * (0.9 - wobble * 0.01), y: h)
            )
            p.addCurve(
                to: CGPoint(x: w * 0.3, y: h),
                control1: CGPoint(x: w * 0.55, y: h),
                control2: CGPoint(x: w * 0.45, y: h)
            )
            p.addCurve(
                to: CGPoint(x: 0, y: h * 0.4),
                control1: CGPoint(x: w * (0.1 + wobble * 0.01), y: h),
                control2: CGPoint(x: 0, y: h * 0.7)
            )
            p.addCurve(
                to: CGPoint(x: w * 0.5, y: 0),
                control1: CGPoint(x: 0, y: h * 0.15),
                control2: CGPoint(x: w * (0.15 - wobble * 0.01), y: 0)
            )
        }
    }
}

// MARK: — Bloodshot Eye

struct BloodshotEye: View {
    let blink: Bool
    let mood: NormMood

    var body: some View {
        ZStack {
            Circle().fill(.white)
            // Bloodshot veins
            ForEach(0..<4, id: \.self) { i in
                BloodshotVein(angle: Double(i) * 45)
            }
            // Iris
            Circle()
                .fill(Color(hex: "#2D2D30"))
                .frame(width: 10, height: 10)
            // Pupil
            Circle()
                .fill(.black)
                .frame(width: 5, height: 5)
            // Tiny red dot (always tired)
            Circle()
                .fill(Color.shamePrimary.opacity(0.6))
                .frame(width: 2, height: 2)
                .offset(x: 2, y: -2)
            // Blink overlay
            if blink {
                Capsule()
                    .fill(Color(hex: "#3A3A3C"))
                    .frame(height: 18)
            }
        }
        .clipShape(Circle())
    }
}

struct BloodshotVein: View {
    let angle: Double
    var body: some View {
        Path { p in
            p.move(to: CGPoint(x: 9, y: 9))
            p.addLine(to: CGPoint(x: 9 + 6 * cos(angle * .pi / 180),
                                  y: 9 + 6 * sin(angle * .pi / 180)))
        }
        .stroke(Color.shamePrimary.opacity(0.35), lineWidth: 0.8)
        .frame(width: 18, height: 18)
    }
}

// MARK: — Norm's Phone

struct NormPhoneView: View {
    let scale: CGFloat
    let mood: NormMood

    @State private var screenGlow: Double = 0.5

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 3 * scale, style: .continuous)
                .fill(Color(hex: "#1A1A1A"))
                .frame(width: 22 * scale, height: 30 * scale)
                .overlay(
                    RoundedRectangle(cornerRadius: 3 * scale, style: .continuous)
                        .stroke(Color(hex: "#555"), lineWidth: 1)
                )
            // Screen glow
            RoundedRectangle(cornerRadius: 2 * scale, style: .continuous)
                .fill(Color(hex: "#4FC3F7").opacity(screenGlow))
                .frame(width: 18 * scale, height: 24 * scale)
                .blur(radius: 2)
            // Fake app icons
            VStack(spacing: 2 * scale) {
                ForEach(0..<3) { _ in
                    HStack(spacing: 2 * scale) {
                        ForEach(0..<3) { _ in
                            RoundedRectangle(cornerRadius: 1, style: .continuous)
                                .fill(randomAppColor())
                                .frame(width: 4 * scale, height: 4 * scale)
                        }
                    }
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                screenGlow = 0.8
            }
        }
    }

    private func randomAppColor() -> Color {
        let colors: [Color] = [.shamePrimary, .shameSecondary, .shameAccent,
                                Color(hex: "#AF52DE"), Color(hex: "#0A84FF")]
        return colors.randomElement() ?? .shameAccent
    }
}

// MARK: — Arms

struct NormArmsView: View {
    let mood: NormMood
    let scale: CGFloat
    let armRaise: CGFloat

    var body: some View {
        ZStack {
            // Left arm
            NormArm(isLeft: true, raise: armRaise, mood: mood, scale: scale)
            // Right arm
            NormArm(isLeft: false, raise: armRaise, mood: mood, scale: scale)
        }
        .frame(width: 80 * scale, height: 90 * scale)
    }
}

struct NormArm: View {
    let isLeft: Bool
    let raise: CGFloat
    let mood: NormMood
    let scale: CGFloat

    var body: some View {
        let xOffset = isLeft ? -36 * scale : 36 * scale
        let baseY: CGFloat = 10 * scale
        let raisedY: CGFloat = -20 * scale
        let yOffset = baseY + (raisedY - baseY) * raise

        Capsule()
            .fill(Color(hex: "#3A3A3C"))
            .frame(width: 10 * scale, height: 22 * scale)
            .rotationEffect(.degrees(isLeft ? (-30.0 - Double(raise) * 60.0) : (30.0 + Double(raise) * 60.0)))
            .offset(x: xOffset, y: yOffset)
    }
}

// MARK: — Animated Norm Container (convenience)

struct AnimatedNorm: View {
    var mood: NormMood = .idle
    var size: CGFloat = 1.0
    var subtitle: String? = nil

    var body: some View {
        VStack(spacing: 8) {
            NormView(mood: mood, scale: size)
                .frame(width: 80 * size, height: 90 * size)
                .animation(.spring(response: 0.5, dampingFraction: 0.7), value: mood)
            if let subtitle {
                Text(subtitle)
                    .font(AppFonts.caption())
                    .foregroundColor(.shameSubtext)
                    .multilineTextAlignment(.center)
            }
        }
    }
}
