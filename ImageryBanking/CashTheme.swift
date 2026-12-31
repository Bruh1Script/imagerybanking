import SwiftUI

enum CashTheme {
    static let cashGreen = Color(hex: "#00E013")
    static let neonGreen = Color(hex: "#00D632")
    static let slate = Color(hex: "#27455C")
    static let citron = Color(hex: "#D8FF14")
    static let avatarBlue = Color(hex: "#3B5BFF")
    static let surfaceWhite = Color.white
    static let inkBlack = Color.black
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
