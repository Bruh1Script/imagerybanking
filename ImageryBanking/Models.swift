import Foundation
import SwiftUI

struct AccountItem: Identifiable, Codable {
    let id: UUID
    var title: String
    var mask: String
    var balance: Double
    var label: String
    var isCredit: Bool

    init(id: UUID = UUID(), title: String, mask: String, balance: Double, label: String, isCredit: Bool = false) {
        self.id = id
        self.title = title
        self.mask = mask
        self.balance = balance
        self.label = label
        self.isCredit = isCredit
    }
}

struct ActivityItem: Identifiable, Codable {
    let id: UUID
    var merchant: String
    var dateText: String
    var amount: Double
    var pending: Bool

    init(id: UUID = UUID(), merchant: String, dateText: String, amount: Double, pending: Bool = false) {
        self.id = id
        self.merchant = merchant
        self.dateText = dateText
        self.amount = amount
        self.pending = pending
    }
}

@MainActor
final class BankLedger: ObservableObject {
    @Published var accounts: [AccountItem] = [
        AccountItem(title: "CHASE TOTAL CHECKING", mask: "...4819", balance: 18420.64, label: "Available balance"),
        AccountItem(title: "CHASE PREMIER SAVINGS", mask: "...9032", balance: 62500.00, label: "Present balance"),
        AccountItem(title: "SAPPHIRE RESERVE", mask: "...7741", balance: 1420.18, label: "Current balance", isCredit: true)
    ]

    @Published var activities: [ActivityItem] = [
        ActivityItem(merchant: "TARGET 0001482", dateText: "Today", amount: -114.28, pending: true),
        ActivityItem(merchant: "PAYROLL DIRECT DEP", dateText: "Dec 30", amount: 3180.00),
        ActivityItem(merchant: "CHIPOTLE ONLINE", dateText: "Dec 29", amount: -16.85),
        ActivityItem(merchant: "SHELL OIL", dateText: "Dec 28", amount: -52.10)
    ]

    func recordEntry(accountIndex: Int, merchant: String, amount: Double, pending: Bool) {
        guard accounts.indices.contains(accountIndex) else { return }
        if accounts[accountIndex].isCredit {
            accounts[accountIndex].balance = max(0, accounts[accountIndex].balance + max(0, -amount))
        } else {
            accounts[accountIndex].balance += amount
        }
        activities.insert(
            ActivityItem(merchant: merchant.uppercased(), dateText: "Just now", amount: amount, pending: pending),
            at: 0
        )
    }
}

enum BrandTheme {
    static let royalBlue = Color(red: 0.06, green: 0.32, blue: 0.73)
    static let cobalt = Color(red: 0.07, green: 0.48, blue: 0.80)
    static let canvas = Color(red: 0.94, green: 0.95, blue: 0.97)
}
