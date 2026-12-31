import SwiftUI

struct EditorSheet: View {
    @EnvironmentObject private var ledger: BankLedger
    @Environment(\.dismiss) private var dismiss

    @State private var selectedAccount = 0
    @State private var merchant = "APPLE.COM/BILL"
    @State private var deltaAmount = -250.0
    @State private var pending = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Balance Sliders").font(.headline)

                        ForEach(ledger.accounts.indices, id: \.self) { idx in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(ledger.accounts[idx].title)
                                        .font(.caption.weight(.semibold))
                                    Spacer()
                                    Text(ledger.accounts[idx].balance, format: .currency(code: "USD"))
                                        .font(.subheadline.weight(.semibold))
                                        .monospacedDigit()
                                }
                                Slider(value: $ledger.accounts[idx].balance, in: 0...250_000, step: 50)
                                    .tint(BrandTheme.royalBlue)
                            }
                            .padding(12)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Inject Activity").font(.headline)

                        Picker("Account", selection: $selectedAccount) {
                            ForEach(ledger.accounts.indices, id: \.self) { idx in
                                Text(ledger.accounts[idx].mask).tag(idx)
                            }
                        }
                        .pickerStyle(.segmented)

                        TextField("Merchant", text: $merchant)
                            .textFieldStyle(.roundedBorder)

                        HStack {
                            Text("Amount")
                            Spacer()
                            Text(deltaAmount, format: .currency(code: "USD"))
                                .monospacedDigit()
                        }
                        Slider(value: $deltaAmount, in: -10_000...10_000, step: 25)
                            .tint(BrandTheme.cobalt)

                        Toggle("Pending status", isOn: $pending)

                        Button("Post to Ledger") {
                            ledger.recordEntry(
                                accountIndex: selectedAccount,
                                merchant: merchant,
                                amount: deltaAmount,
                                pending: pending
                            )
                            dismiss()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(BrandTheme.royalBlue)
                        .frame(maxWidth: .infinity)
                    }
                    .padding(12)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .padding()
            }
            .navigationTitle("Balance Controls")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
