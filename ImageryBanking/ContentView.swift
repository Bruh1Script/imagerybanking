import SwiftUI

struct ContentView: View {
    @StateObject private var theme = ThemeManager()
    @State private var selectedTab = 0

    var body: some View {
        let isDark = theme.resolvedColorScheme == .dark

        ZStack {
            LinearGradient(
                colors: isDark
                    ? [Color(red: 0.05, green: 0.07, blue: 0.14), Color(red: 0.12, green: 0.17, blue: 0.30)]
                    : [Color(red: 0.90, green: 0.94, blue: 1.00), Color(red: 0.76, green: 0.85, blue: 0.98)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 18) {
                HStack(spacing: 12) {
                    Image("MercuryLogo")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 44, height: 44)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Color.white.opacity(0.45), lineWidth: 1)
                        )

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Bank of Mercury")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(isDark ? .white : .black)
                        Text("WindUI Refractive Shell")
                            .font(.caption)
                            .foregroundStyle((isDark ? Color.white : Color.black).opacity(0.65))
                    }

                    Spacer()

                    Picker("Theme", selection: $theme.mode) {
                        ForEach(MercuryThemeMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 165)
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(isDark ? 0.16 : 0.62),
                                    Color.cyan.opacity(isDark ? 0.08 : 0.20)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .stroke(
                                    LinearGradient(
                                        colors: [Color.white.opacity(0.75), Color.white.opacity(0.15)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1
                                )
                        )
                )

                VStack(alignment: .leading, spacing: 8) {
                    Text("Available Balance")
                        .font(.subheadline)
                        .foregroundStyle((isDark ? Color.white : Color.black).opacity(0.7))
                    Text("$14,820.50")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(isDark ? .white : .black)
                    Text("Demo balances for UI preview")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(isDark ? 0.14 : 0.55),
                                    Color.blue.opacity(isDark ? 0.12 : 0.18)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .stroke(Color.white.opacity(0.45), lineWidth: 1)
                        )
                )

                Spacer()

                HStack {
                    ForEach(["Home", "Cards", "Activity"], id: \.self) { label in
                        let idx = ["Home", "Cards", "Activity"].firstIndex(of: label) ?? 0
                        Button {
                            selectedTab = idx
                        } label: {
                            Text(label)
                                .font(.footnote.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(selectedTab == idx ? Color.white.opacity(0.32) : Color.clear)
                                )
                        }
                        .foregroundStyle(isDark ? .white : .black)
                    }
                }
                .padding(6)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.white.opacity(isDark ? 0.12 : 0.45))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(Color.white.opacity(0.4), lineWidth: 1)
                        )
                )
            }
            .padding(18)
        }
        .preferredColorScheme(theme.resolvedColorScheme)
    }
}
