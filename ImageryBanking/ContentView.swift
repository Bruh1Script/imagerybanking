import SwiftUI

struct ContentView: View {
    @State private var store = DebugStore()
    @State private var showCashDetail = false
    @State private var showDebugMaster = false
    @State private var showAddMoney = false
    @State private var showPaySheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    walletHeader

                    Button {
                        showCashDetail = true
                    } label: {
                        AppleCashCardView(balance: store.balance, showBalance: true)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal)

                    if !store.cards.isEmpty {
                        passStack
                            .padding(.horizontal)
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 40)
            }
            .background(Color(.systemGroupedBackground))
            .overlay(alignment: .bottomTrailing) {
                Button {
                    showDebugMaster = true
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.black)
                        .frame(width: 44, height: 44)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.12), radius: 6, y: 2)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
            }
        }
        .sheet(isPresented: $showCashDetail) {
            AppleCashDetailView(
                store: store,
                onOpenDebug: { showDebugMaster = true },
                onSendOrRequest: { showPaySheet = true }
            )
        }
        .sheet(isPresented: $showDebugMaster) {
            DebugMasterSheet(store: store)
        }
        .sheet(isPresented: $showAddMoney) {
            AddMoneySheet(store: store)
        }
        .sheet(isPresented: $showPaySheet) {
            PayOptionsSheet(contacts: store.contacts)
        }
    }

    private var walletHeader: some View {
        HStack {
            Text("Wallet")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(.black)
            Spacer()
            HStack(spacing: 10) {
                Button { showAddMoney = true } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.black)
                        .frame(width: 38, height: 38)
                        .background(Color.white)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
                }
                HStack(spacing: 16) {
                    Button { showAddMoney = true } label: {
                        Image(systemName: "shippingbox")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.black)
                    }
                    Button { showDebugMaster = true } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.black)
                    }
                }
                .padding(.horizontal, 14)
                .frame(height: 38)
                .background(Color.white)
                .clipShape(Capsule())
                .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
            }
        }
        .padding(.horizontal)
    }

    private var passStack: some View {
        VStack(spacing: -28) {
            ForEach(store.cards) { card in
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(card.label)
                            .font(.headline.bold())
                            .foregroundStyle(.white)
                        Text("•••• \(card.last4)")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    Spacer()
                }
                .padding(18)
                .frame(maxWidth: .infinity)
                .frame(height: 92, alignment: .top)
                .background(Color(hex: card.accentHex))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.12), radius: 4, y: -1)
            }
        }
    }
}

private struct AppleCashCardView: View {
    let balance: Double
    let showBalance: Bool

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.black)

            Canvas { context, size in
                let center = CGPoint(x: size.width / 2, y: size.height * 1.05)
                let rings = 8
                for ring in 1...rings {
                    let radius = CGFloat(ring) * (size.height * 0.115)
                    let count = ring * 7
                    for i in 0..<count {
                        let angle = .pi + (.pi * Double(i) / Double(max(count - 1, 1)))
                        let x = center.x + cos(angle) * radius
                        let y = center.y + sin(angle) * radius
                        guard x > 8, x < size.width - 8, y > 40, y < size.height - 6 else { continue }
                        let dotSize = CGFloat(3.5 + Double(rings - ring) * 0.55)
                        let rect = CGRect(x: x - dotSize / 2, y: y - dotSize / 2, width: dotSize, height: dotSize)
                        let hueShift = Double(i) / Double(count)
                        let color = Color(
                            red: 0.25 + hueShift * 0.35,
                            green: 0.72 + (1.0 - hueShift) * 0.2,
                            blue: 0.65 + hueShift * 0.25
                        )
                        context.fill(Path(ellipseIn: rect), with: .color(color.opacity(0.9)))
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 18))

            HStack(alignment: .center) {
                HStack(spacing: 4) {
                    Image(systemName: "applelogo")
                        .font(.system(size: 20, weight: .semibold))
                    Text("Cash")
                        .font(.system(size: 22, weight: .semibold))
                }
                .foregroundStyle(.white)

                Spacer()

                if showBalance {
                    Text(balance, format: .currency(code: "USD"))
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.white)
                        .monospacedDigit()
                }
            }
            .padding(18)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 220)
        .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
    }
}

private struct AppleCashDetailView: View {
    @Bindable var store: DebugStore
    @Environment(\.dismiss) private var dismiss
    let onOpenDebug: () -> Void
    let onSendOrRequest: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.black)
                            .frame(width: 38, height: 38)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
                    }
                    Spacer()
                    HStack(spacing: 16) {
                        Image(systemName: "creditcard")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.black)
                        Button { onOpenDebug() } label: {
                            Image(systemName: "ellipsis")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(.black)
                        }
                    }
                    .padding(.horizontal, 14)
                    .frame(height: 38)
                    .background(Color.white)
                    .clipShape(Capsule())
                    .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
                }
                .padding(.horizontal)

                AppleCashCardView(balance: store.balance, showBalance: false)
                    .padding(.horizontal)

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Balance")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text(store.balance, format: .currency(code: "USD"))
                            .font(.system(size: 26, weight: .bold))
                            .monospacedDigit()
                    }
                    Spacer()
                    Button { onSendOrRequest() } label: {
                        Text("Send or Request")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 18)
                            .frame(height: 40)
                            .background(Color.black)
                            .clipShape(Capsule())
                    }
                }
                .padding(16)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal)

                HStack(spacing: 10) {
                    Text("Green Dot\nBank")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text("FDIC")
                        .font(.system(size: 18, weight: .heavy))
                        .foregroundStyle(Color(hex: "#003087"))
                    Text("FDIC-Insured - Backed by the full faith and credit of the U.S. Government")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .italic()
                }
                .padding(.horizontal)

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Latest Transactions")
                            .font(.title3.bold())
                        Spacer()
                        Image(systemName: "line.3.horizontal.decrease.circle.fill")
                            .font(.title3)
                            .foregroundStyle(Color(.systemGray3))
                    }
                    .padding(.horizontal)

                    if store.purchases.isEmpty {
                        Text("No transactions yet.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(16)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .padding(.horizontal)
                    } else {
                        VStack(spacing: 0) {
                            ForEach(Array(store.purchases.enumerated()), id: \.element.id) { idx, tx in
                                HStack(spacing: 12) {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color.black)
                                        .frame(width: 40, height: 40)
                                        .overlay(
                                            Text(String(tx.merchantName.prefix(1)).uppercased())
                                                .font(.headline.bold())
                                                .foregroundStyle(.white)
                                        )
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(tx.merchantName)
                                            .font(.headline)
                                        if tx.status == .refunded {
                                            Text("Refund")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        } else if tx.status == .declined {
                                            Text(tx.declineReason ?? "Declined")
                                                .font(.caption)
                                                .foregroundStyle(.red)
                                        }
                                        Text(tx.date, format: .dateTime.month(.defaultDigits).day(.defaultDigits).year(.twoDigits))
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text(tx.status == .refunded ? "+\(tx.amount.formatted(.currency(code: "USD")))" : tx.amount.formatted(.currency(code: "USD")))
                                        .font(.subheadline.weight(.semibold))
                                        .monospacedDigit()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(14)

                                if idx < store.purchases.count - 1 {
                                    Divider().padding(.leading, 66)
                                }
                            }
                        }
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal)
                    }
                }
            }
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(Color(.systemGroupedBackground))
    }
}
