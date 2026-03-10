import SwiftUI

extension Color {
    static let shamePrimary   = Color(hex: "#FF3B30")  // iOS red — shame color
    static let shameSecondary = Color(hex: "#FF9500")  // warning orange
    static let shameAccent    = Color(hex: "#34C759")  // ironic "success" green
    static let shameBG        = Color(hex: "#1C1C1E")  // dark, like your soul
    static let shameCard      = Color(hex: "#2C2C2E")
    static let shameCardAlt   = Color(hex: "#3A3A3C")
    static let shameText      = Color.white
    static let shameSubtext   = Color(hex: "#EBEBF5").opacity(0.6)

    init(hex: String) {
        var h = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if h.hasPrefix("#") { h.removeFirst() }
        var rgb: UInt64 = 0
        Scanner(string: h).scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255.0
        let g = Double((rgb >> 8)  & 0xFF) / 255.0
        let b = Double(rgb         & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}

struct AppColors {
    static let gradient = LinearGradient(
        colors: [Color.shameBG, Color(hex: "#0D0D0F")],
        startPoint: .top,
        endPoint: .bottom
    )

    static let cardGradient = LinearGradient(
        colors: [Color.shameCard, Color.shameCardAlt],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let shameGradient = LinearGradient(
        colors: [Color.shamePrimary, Color(hex: "#C62020")],
        startPoint: .leading,
        endPoint: .trailing
    )
}
