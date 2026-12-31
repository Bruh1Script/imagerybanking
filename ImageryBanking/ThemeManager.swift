import SwiftUI

enum MercuryThemeMode: String, CaseIterable, Identifiable {
    case auto = "Auto"
    case light = "Light"
    case dark = "Dark"

    var id: String { rawValue }
}

@MainActor
final class ThemeManager: ObservableObject {
    @Published var mode: MercuryThemeMode = .auto

    var resolvedColorScheme: ColorScheme {
        switch mode {
        case .light:
            return .light
        case .dark:
            return .dark
        case .auto:
            let hour = Calendar.current.component(.hour, from: Date())
            return (6..<18).contains(hour) ? .light : .dark
        }
    }
}
