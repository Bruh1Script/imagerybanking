import SwiftUI

struct AddMoneySheet: View {
    @Bindable var store: DebugStore
    @Environment(\.dismiss) private var dismiss

    private let options: [(String, String)] = [
        ("Deposit paper money", "banknote"),
        ("Deposit check", "viewfinder"),
        ("Auto reload", "arrow.2.squarepath"),
        ("Direct deposit", "arrow.down.to.line.circle"),
        ("Get bank or wire transfer", "arrow.turn.down.right"),
        ("Deposit USDC", "qrcode.viewfinder")
    ]

    var body: some View {
        NavigationStack {
            List {
                ForEach(options, id: \.0) { title, icon in
                    HStack(spacing: 14) {
                        Image(systemName: icon)
                            .frame(width: 24)
                        Text(title)
                            .font(.headline)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 6)
                }
            }
            .navigationTitle("Add money")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
