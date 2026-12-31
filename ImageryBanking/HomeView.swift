import SwiftUI

struct RootTabView: View {
    @EnvironmentObject private var ledger: BankLedger
    @State private var showEditor = false

    var body: some View {
        TabView {
            Tab("Accounts", systemImage: "building.columns.fill") {
                AccountsTabView(showEditor: $showEditor)
            }
            Tab("Pay & Transfer", systemImage: "arrow.left.arrow.right") {
                TransferTabView(showEditor: $showEditor)
            }
            Tab("Plan & Track", systemImage: "chart.pie") {
                PlanTabView(showEditor: $showEditor)
            }
            Tab("More", systemImage: "line.3.horizontal") {
                MoreTabView(showEditor: $showEditor)
            }
        }
        .tint(BrandTheme.royalBlue)
        .sheet(isPresented: $showEditor) {
            EditorSheet()
                .presentationDetents([.medium, .large])
        }
    }
}

struct AccountsTabView: View {
    @EnvironmentObject private var ledger: BankLedger
    @Binding var showEditor: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    HStack(spacing: 10) {
                        Button("Pay & Transfer") { showEditor = true }
                            .buttonStyle(.borderedProminent)
                            .tint(BrandTheme.royalBlue)

                        Button("Deposit Checks") { showEditor = true }
                            .buttonStyle(.bordered)

                        Button("Adjust") { showEditor = true }
                            .buttonStyle(.bordered)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.top, 8)

                    VStack(alignment: .leading, spacing: 0) {
                        HStack {
                            Text("Accounts").font(.headline)
                            Spacer()
                            Text("Triple-tap balance to edit")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)

                        Divider()

                        ForEach(Array(ledger.accounts.enumerated()), id: \.element.id) { idx, acct in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(acct.title)
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(BrandTheme.royalBlue)
                                    Text(acct.mask)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(.tertiary)
                                }

                                HStack(alignment: .firstTextBaseline) {
                                    Text(acct.balance, format: .currency(code: "USD"))
                                        .font(.system(size: 26, weight: .semibold))
                                        .monospacedDigit()
                                        .onTapGesture(count: 3) { showEditor = true }
                                    Spacer()
                                    Text(acct.label)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(16)

                            if idx < ledger.accounts.count - 1 {
                                Divider().padding(.leading, 16)
                            }
                        }
                    }
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 0) {
                        Text("Recent activity")
                            .font(.headline)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)

                        Divider()

                        ForEach(ledger.activities) { item in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.merchant)
                                        .font(.subheadline.weight(.semibold))
                                    HStack(spacing: 6) {
                                        Text(item.dateText)
                                        if item.pending {
                                            Text("PENDING")
                                                .font(.caption2.weight(.bold))
                                                .foregroundStyle(BrandTheme.cobalt)
                                        }
                                    }
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(item.amount, format: .currency(code: "USD"))
                                    .font(.subheadline.weight(.semibold))
                                    .monospacedDigit()
                                    .foregroundStyle(item.amount >= 0 ? Color.green.opacity(0.85) : .primary)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            Divider().padding(.leading, 16)
                        }
                    }
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .padding(.horizontal)
                }
                .padding(.bottom, 24)
            }
            .background(BrandTheme.canvas.ignoresSafeArea())
            .navigationTitle("CHASE")
            .toolbarBackground(BrandTheme.royalBlue, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Edit", systemImage: "slider.horizontal.3") { showEditor = true }
                }
            }
        }
    }
}

struct TransferTabView: View {
    @Binding var showEditor: Bool
    var body: some View {
        NavigationStack {
            List {
                Button("Transfer between accounts") { showEditor = true }
                Button("Send money") { showEditor = true }
                Button("Pay bills") { showEditor = true }
            }
            .navigationTitle("Pay & Transfer")
        }
    }
}

struct PlanTabView: View {
    @EnvironmentObject private var ledger: BankLedger
    @Binding var showEditor: Bool

    var netCash: Double {
        ledger.accounts.filter { !$0.isCredit }.reduce(0) { $0 + $1.balance }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Net Cash") {
                    Text(netCash, format: .currency(code: "USD"))
                        .font(.title2.bold())
                        .monospacedDigit()
                }
                Button("Adjust Balances") { showEditor = true }
            }
            .navigationTitle("Plan & Track")
        }
    }
}

struct MoreTabView: View {
    @Binding var showEditor: Bool
    var body: some View {
        NavigationStack {
            List {
                Button("Card Services & Controls") { showEditor = true }
                Button("Statements & Documents") { showEditor = true }
            }
            .navigationTitle("More")
        }
    }
}
