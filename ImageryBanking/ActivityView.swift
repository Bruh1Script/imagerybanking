import SwiftUI

struct ActivityView: View {
    @Bindable var store: DebugStore
    @Binding var showProfile: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Button { } label: {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.black)
                            .frame(width: 40, height: 40)
                            .background(Color(.systemGray6))
                            .clipShape(Circle())
                    }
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

                if store.purchases.isEmpty {
                    VStack(spacing: 14) {
                        Image(systemName: "leaf.circle")
                            .font(.system(size: 64))
                            .foregroundStyle(CashTheme.cashGreen)
                        Text("Nothing here!")
                            .font(.title2.bold())
                        Text("Your future activity will be organized here.")
                            .foregroundStyle(.secondary)
                        Text("Invite friends, get $15!")
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(Color(.systemGray6))
                            .clipShape(Capsule())
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 48)
                } else {
                    ForEach(store.purchases) { tx in
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(tx.merchantName).fontWeight(.semibold)
                                Text("\(tx.kind.rawValue) · \(tx.status.rawValue)\(tx.location.isEmpty ? "" : " · \(tx.location)")")
                                    .font(.caption)
                                    .foregroundStyle(tx.status == .declined ? .red : .secondary)
                                if let reason = tx.declineReason, !reason.isEmpty {
                                    Text(reason).font(.caption2).foregroundStyle(.red)
                                }
                            }
                            Spacer()
                            Text(tx.amount, format: .currency(code: "USD"))
                                .fontWeight(.semibold)
                                .monospacedDigit()
                                .strikethrough(tx.status == .declined)
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                    }
                }
            }
            .padding(.top, 8)
            .padding(.bottom, 110)
        }
        .background(CashTheme.surfaceWhite)
    }
}
