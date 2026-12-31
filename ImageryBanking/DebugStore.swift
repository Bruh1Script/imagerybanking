import Foundation
import SwiftUI

struct MockOrder: Identifiable, Hashable, Codable {
    var id = UUID()
    var merchantName: String
    var orderDate: Date
    var status: String
    var itemName: String
    var quantity: Int
    var price: Double
    var orderID: String
    var email: String
}

import Foundation
import Observation

enum MockTransactionKind: String, Codable, CaseIterable, Identifiable {
    case purchase = "Purchase"
    case send = "Sent"
    case request = "Requested"
    var id: String { rawValue }
}

enum MockTransactionStatus: String, Codable, CaseIterable, Identifiable {
    case approved = "Approved"
    case declined = "Declined"
    case pending = "Pending"
    case refunded = "Refunded"
    var id: String { rawValue }
}

struct MockCard: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var label: String
    var last4: String
    var accentHex: String
    var artworkName: String
}

struct MockContact: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var cashtag: String
    var initials: String
}

struct MockPurchase: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var kind: MockTransactionKind
    var status: MockTransactionStatus
    var merchantName: String
    var cashtagOrHandle: String
    var category: String
    var location: String
    var cardLast4: String
    var amount: Double
    var date: Date
    var declineReason: String?
    var deductedFromBalance: Bool
}

@Observable
final class DebugStore {
    private let defaults = UserDefaults.standard
    private let storageKey = "imagerybanking.debug_store.v1"

    private struct Snapshot: Codable {
        var balance: Double
        var cards: [MockCard]
        var contacts: [MockContact]
        var orders: [MockOrder] = []
    var purchases: [MockPurchase]
    }

    var balance: Double { didSet { save() } }
    var cards: [MockCard] { didSet { save() } }
    var contacts: [MockContact] { didSet { save() } }
    var orders: [MockOrder] = []
    var purchases: [MockPurchase] { didSet { save() } }

    init() {
        if let data = defaults.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(Snapshot.self, from: data) {
            self.balance = decoded.balance
            self.cards = decoded.cards
            self.contacts = decoded.contacts
            self.purchases = decoded.purchases
        } else {
            self.balance = 0.00
            self.cards = []
            self.contacts = []
            self.purchases = []
            save()
        }
    }

    func setBalance(_ newValue: Double) { balance = newValue }

    func addCard(label: String, last4: String, accentHex: String = "#00E013", artworkName: String = "card_default") {
        let cleaned = String(last4.filter(\.isNumber).suffix(4))
        cards.append(MockCard(
            label: label.trimmingCharacters(in: .whitespacesAndNewlines),
            last4: cleaned.isEmpty ? "0000" : cleaned,
            accentHex: accentHex,
            artworkName: artworkName
        ))
    }

    func removeCard(id: UUID) { cards.removeAll { $0.id == id } }

    func addContact(name: String, cashtag: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let rawTag = cashtag.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedTag = rawTag.hasPrefix("$") ? rawTag : "$\(rawTag)"
        let initials = trimmedName.split(separator: " ").prefix(2).compactMap { $0.first.map(String.init) }.joined().uppercased()
        contacts.append(MockContact(
            name: trimmedName.isEmpty ? "Contact" : trimmedName,
            cashtag: normalizedTag,
            initials: initials.isEmpty ? "CA" : initials
        ))
    }

    func removeContact(id: UUID) { contacts.removeAll { $0.id == id } }

    func injectTransaction(
        kind: MockTransactionKind, status: MockTransactionStatus, merchantName: String,
        cashtagOrHandle: String, category: String, location: String, cardLast4: String,
        amount: Double, date: Date = Date(), declineReason: String?, applyToBalance: Bool
    ) {
        let cleaned = String(cardLast4.filter(\.isNumber).suffix(4))
        let tx = MockPurchase(
            kind: kind, status: status,
            merchantName: merchantName.trimmingCharacters(in: .whitespacesAndNewlines),
            cashtagOrHandle: cashtagOrHandle.trimmingCharacters(in: .whitespacesAndNewlines),
            category: category, location: location,
            cardLast4: cleaned.isEmpty ? "0000" : cleaned,
            amount: amount, date: date,
            declineReason: status == .declined ? declineReason : nil,
            deductedFromBalance: applyToBalance
        )
        purchases.insert(tx, at: 0)
        guard applyToBalance else { return }
        switch (kind, status) {
        case (.purchase, .approved), (.send, .approved): balance -= abs(amount)
        case (.request, .approved), (.purchase, .refunded): balance += abs(amount)
        default: break
        }
    }

    func deletePurchase(id: UUID) { purchases.removeAll { $0.id == id } }

    func resetAll() {
        balance = 0.00; cards = []; contacts = []; purchases = []
    }

    private func save() {
        let snap = Snapshot(balance: balance, cards: cards, contacts: contacts, purchases: purchases)
        if let data = try? JSONEncoder().encode(snap) { defaults.set(data, forKey: storageKey) }
    }
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
