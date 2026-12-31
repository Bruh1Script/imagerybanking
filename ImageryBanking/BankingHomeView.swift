import SwiftUI

private struct CashBannerItem: Identifiable {
    let id = UUID()
    let title: String
    let color: Color
}

struct BankingHomeView: View {
    @Bindable var store: DebugStore
    @Binding var showProfile: Bool
    @Binding var showAddMoney: Bool
    @State private var balanceHidden = false
    @State private var bannerIndex = 0

    private let banners: [CashBannerItem] = [
        CashBannerItem(title: "Get your free card", color: Color(hex: "#9EE82C")),
        CashBannerItem(title: "Get your free card", color: Color(hex: "#E85D9A"))
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                topBar
                bannerCarousel
                balanceSection
                actionButtons
                cardsRow
                moreForYouSection
            }
            .padding(.top, 8)
            .padding(.bottom, 110)
        }
        .background(CashTheme.surfaceWhite)
    }

    private var topBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.black)
                .frame(width: 40, height: 40)
                .background(Color(.systemGray6))
                .clipShape(Circle())
            Spacer()
            Button { showProfile = true } label: {
                Image(systemName: "person.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(CashTheme.avatarBlue)
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal)
    }

    private var bannerCarousel: some View {
        TabView(selection: $bannerIndex) {
            ForEach(Array(banners.enumerated()), id: \.offset) { idx, item in
                bannerCard(item)
                    .tag(idx)
            }
        }
        .frame(height: 92)
        .tabViewStyle(.page(indexDisplayMode: .never))
    }

    private func bannerCard(_ item: CashBannerItem) -> some View {
        let pillLabel = Label {
            Text(item.title)
                .font(.subheadline.weight(.semibold))
        } icon: {
            Image(systemName: "creditcard.fill")
                .font(.subheadline.weight(.semibold))
        }

        return HStack {
            pillLabel
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Color.black.opacity(0.85))
                .foregroundStyle(.white)
                .clipShape(Capsule())
            Spacer()
        }
        .padding(.horizontal)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(item.color)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .padding(.horizontal)
    }

    private var balanceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                HStack(spacing: 4) {
                    Text("Cash balance").font(.headline)
                    Image(systemName: "chevron.right").font(.subheadline.weight(.semibold))
                }
                Spacer()
                Button { balanceHidden.toggle() } label: {
                    Image(systemName: balanceHidden ? "eye.slash" : "eye").foregroundStyle(.black)
                }
            }
            Text(balanceHidden ? "••••" : store.balance.formatted(.currency(code: "USD")))
                .font(.system(size: 42, weight: .bold))
                .monospacedDigit()
        }
        .padding(.horizontal)
    }

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button { showAddMoney = true } label: {
                Text("Add money")
                    .font(.headline)
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color(.systemGray6))
                    .clipShape(Capsule())
            }
            Button {} label: {
                Text("Withdraw")
                    .font(.headline)
                    .foregroundStyle(Color(.systemGray2))
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color(.systemGray6).opacity(0.6))
                    .clipShape(Capsule())
            }
        }
        .padding(.horizontal)
    }

    @ViewBuilder
    private var cardsRow: some View {
        if !store.cards.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(store.cards) { card in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(card.label).font(.headline).foregroundStyle(.white)
                            Spacer()
                            Text("•••• \(card.last4)")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.white.opacity(0.85))
                        }
                        .padding()
                        .frame(width: 170, height: 105)
                        .background(Color(hex: card.accentHex))
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    private var moreForYouSection: some View {
        let items: [(String, String, String)] = [
            ("Cash App Mobile", "Bring your number and get 1 month free", "iphone"),
            ("Stocks", "Invest with $1", "chart.line.uptrend.xyaxis"),
            ("Pools", "Collect money with anyone", "shippingbox"),
            ("Savings", "Up to 3.75% interest", "leaf"),
            ("Family", "Custom cards for your kids", "person.2"),
            ("Bitcoin", "Buy, use, and earn", "bitcoinsign.circle"),
            ("Earnings", "$0.00 this month", "dollarsign.square"),
            ("Taxes", "Estimate refund", "doc.text")
        ]

        return VStack(alignment: .leading, spacing: 14) {
            Text("More for you")
                .font(.title2.bold())
                .padding(.horizontal)
            ForEach(items, id: \.0) { title, subtitle, icon in
                HStack(spacing: 14) {
                    Image(systemName: icon)
                        .font(.title3)
                        .frame(width: 44, height: 44)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title).font(.headline)
                        Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("Start")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color(.systemGray6))
                        .clipShape(Capsule())
                }
                .padding(.horizontal)
            }
        }
    }
}
