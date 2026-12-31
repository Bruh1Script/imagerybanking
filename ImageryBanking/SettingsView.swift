import SwiftUI

struct SettingsView: View {
    @ObservedObject var theme: ThemeManager
    @ObservedObject var cardsStore: CardsStore
    let isDark: Bool

    @State private var faceIDEnabled = true
    @State private var showSignedOutNotice = false
    @State private var activeDoc: LegalDoc?

    enum LegalDoc: String, Identifiable {
        case privacy = "Privacy Notice"
        case terms = "Terms of Service"
        case openSource = "Open Source Software"

        var id: String { rawValue }

        var bodyText: String {
            switch self {
            case .privacy:
                return "Bank of Mercury stores interface preferences and locally entered card records on-device with no third-party ad tracking."
            case .terms:
                return "Use of the Bank of Mercury client interface is subject to your account agreement, device security policies, and applicable terms."
            case .openSource:
                return "Built with Apple Swift, SwiftUI, and project generation tooling. Third-party attributions are listed here as components are integrated."
            }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    settingsRow(icon: "person.crop.circle", title: "Personal information", subtitle: "Name, email, phone, address")
                    settingsRow(icon: "building.columns", title: "Linked Banks", subtitle: "Connected institutions & accounts")

                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 12) {
                            Image(systemName: "lock.shield")
                                .font(.title3)
                                .foregroundStyle(isDark ? .white : .black)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Security")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(isDark ? .white : .black)
                                Text("Biometric sign-in & session lock")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Toggle("", isOn: $faceIDEnabled)
                                .labelsHidden()
                        }
                    }
                    .padding(14)
                    .background(glassCard(radius: 18))

                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 12) {
                            Image(systemName: "paintbrush")
                                .font(.title3)
                                .foregroundStyle(isDark ? .white : .black)
                            Text("Themes")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(isDark ? .white : .black)
                        }

                        Picker("Theme", selection: $theme.mode) {
                            ForEach(MercuryThemeMode.allCases) { mode in
                                Text(mode.rawValue).tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(14)
                    .background(glassCard(radius: 18))

                    Button {
                        cardsStore.cards.removeAll()
                        cardsStore.selectedCardID = nil
                        showSignedOutNotice = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .font(.title3)
                            Text("Log out")
                                .font(.subheadline.weight(.semibold))
                            Spacer()
                        }
                        .foregroundStyle(Color.red)
                        .padding(14)
                        .background(glassCard(radius: 18))
                    }

                    VStack(spacing: 0) {
                        legalRow(doc: .privacy)
                        Divider().opacity(0.25)
                        legalRow(doc: .terms)
                        Divider().opacity(0.25)
                        legalRow(doc: .openSource)
                    }
                    .background(glassCard(radius: 18))
                }
                .padding(16)
                .padding(.bottom, 96)
            }
            .navigationTitle("Settings")
            .sheet(item: $activeDoc) { doc in
                NavigationStack {
                    ScrollView {
                        Text(doc.bodyText)
                            .font(.body)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(20)
                    }
                    .navigationTitle(doc.rawValue)
                    .navigationBarTitleDisplayMode(.inline)
                }
            }
            .alert("Logged out", isPresented: $showSignedOutNotice) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Session cleared.")
            }
        }
    }

    private func settingsRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(isDark ? .white : .black)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(isDark ? .white : .black)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .background(glassCard(radius: 18))
    }

    private func legalRow(doc: LegalDoc) -> some View {
        Button {
            activeDoc = doc
        } label: {
            HStack {
                Text(doc.rawValue)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(isDark ? .white : .black)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(14)
        }
    }

    private func glassCard(radius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(isDark ? 0.14 : 0.62),
                        Color.cyan.opacity(isDark ? 0.06 : 0.16)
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
