import SwiftUI

struct AppFonts {
    // Chunky, bold, round — like Duolingo but angrier
    static func display(_ size: CGFloat) -> Font {
        .system(size: size, weight: .black, design: .rounded)
    }
    static func headline(_ size: CGFloat = 22) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }
    static func body(_ size: CGFloat = 17) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }
    static func caption(_ size: CGFloat = 13) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }
    static func fine(_ size: CGFloat = 11) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }
}

// Convenience view modifiers
extension Text {
    func shameDisplay(_ size: CGFloat = 48) -> Text {
        self.font(AppFonts.display(size)).foregroundColor(.shameText)
    }
    func shameHeadline(_ size: CGFloat = 22) -> Text {
        self.font(AppFonts.headline(size)).foregroundColor(.shameText)
    }
}

extension View {
    func shameCard() -> some View {
        self
            .background(AppColors.cardGradient)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: .black.opacity(0.4), radius: 12, x: 0, y: 6)
    }

    func primaryButton() -> some View {
        self
            .font(AppFonts.headline())
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(AppColors.shameGradient)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: Color.shamePrimary.opacity(0.4), radius: 8, x: 0, y: 4)
    }

    func secondaryButton() -> some View {
        self
            .font(AppFonts.headline())
            .foregroundColor(.shameText)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(Color.shameCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    func shakeAnimation(trigger: Bool) -> some View {
        self.modifier(ShakeEffect(trigger: trigger))
    }
}

struct ShakeEffect: ViewModifier {
    let trigger: Bool
    @State private var offset: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .offset(x: offset)
            .onChange(of: trigger) { _, new in
                guard new else { return }
                withAnimation(.spring(response: 0.1, dampingFraction: 0.2).repeatCount(4)) {
                    offset = 8
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    withAnimation { offset = 0 }
                }
            }
    }
}
