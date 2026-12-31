import SwiftUI

struct ContentView: View {
    @StateObject private var theme = ThemeManager()
    @StateObject private var cardsStore = CardsStore()
    @State private var selectedTab = 0

    var body: some View {
        let isDark = theme.resolvedColorScheme == .dark

        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: isDark
                    ? [Color(red: 0.05, green: 0.07, blue: 0.14), Color(red: 0.12, green: 0.17, blue: 0.30)]
                    : [Color(red: 0.90, green: 0.94, blue: 1.00), Color(red: 0.76, green: 0.85, blue: 0.98)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Group {
                switch selectedTab {
                case 1:
                    CardsView(store: cardsStore, isDark: isDark)
                case 2:
                    SettingsView(theme: theme, cardsStore: cardsStore, isDark: isDark)
                default:
                    homeTab(isDark: isDark)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            bottomDock(isDark: isDark)
                .padding(.horizontal, 16)
                .padding(.bottom, 10)
        }
        .preferredColorScheme(theme.resolvedColorScheme)
    }

    private func homeTab(isDark: Bool) -> some View {
        ScrollView {
            VStack(spacing: 16) {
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
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                            .foregroundStyle(isDark ? .white : .black)
                        Text("Checking & Cards")
                            .font(.caption)
                            .foregroundStyle((isDark ? Color.white : Color.black).opacity(0.65))
                    }

                    Spacer()
                }
                .padding(16)
                .background(glassPanel(isDark: isDark, radius: 22))

                VStack(alignment: .leading, spacing: 8) {
                    Text("Available Balance")
                        .font(.subheadline)
                        .foregroundStyle((isDark ? Color.white : Color.black).opacity(0.7))
                    Text("$0.00")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(isDark ? .white : .black)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .background(glassPanel(isDark: isDark, radius: 24))

                HStack(spacing: 12) {
                    Button {
                        selectedTab = 1
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: "creditcard.fill")
                            Text("Cards (\(cardsStore.cards.count))")
                                .font(.caption.weight(.semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(glassPanel(isDark: isDark, radius: 18))
                    }
                    .foregroundStyle(isDark ? .white : .black)

                    Button {
                        selectedTab = 2
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: "gearshape.fill")
                            Text("Settings")
                                .font(.caption.weight(.semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(glassPanel(isDark: isDark, radius: 18))
                    }
                    .foregroundStyle(isDark ? .white : .black)
                }
            }
            .padding(18)
            .padding(.bottom, 96)
        }
    }

    private func bottomDock(isDark: Bool) -> some View {
        let items = [
            ("Home", "house.fill", 0),
            ("Cards", "creditcard.fill", 1),
            ("Settings", "gearshape.fill", 2)
        ]

        return HStack(spacing: 6) {
            ForEach(items, id: \.2) { title, icon, idx in
                Button {
                    selectedTab = idx
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: icon)
                            .font(.system(size: 15, weight: .semibold))
                        Text(title)
                            .font(.caption2.weight(.semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(selectedTab == idx ? Color.white.opacity(isDark ? 0.22 : 0.55) : Color.clear)
                    )
                }
                .foregroundStyle(isDark ? .white : .black)
            }
        }
        .padding(6)
        .background(glassPanel(isDark: isDark, radius: 20))
    }

    private func glassPanel(isDark: Bool, radius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(isDark ? 0.16 : 0.62),
                        Color.cyan.opacity(isDark ? 0.08 : 0.18)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(Color.white.opacity(0.45), lineWidth: 1)
            )
    }
}
