import SwiftUI

struct DebugMasterSheet: View {
    @Bindable var store: DebugStore
    @Environment(\.dismiss) private var dismiss

    @State private var showChangeBalance = false
    @State private var showAddCard = false
    @State private var showAddContact = false
    @State private var showAddPurchase = false

    var body: some View {
        NavigationStack {
            List {
                Section("Balance") {
                    HStack {
                        Text("Current Balance")
                        Spacer()
                        Text(store.balance, format: .currency(code: "USD")).monospacedDigit().fontWeight(.semibold)
                    }
                    Button("Change Balance") { showChangeBalance = true }.fontWeight(.semibold)
                }

                Section("Custom Cards") {
                    ForEach(store.cards) { card in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(card.label).fontWeight(.medium)
                                Text("•••• \(card.last4) · \(card.artworkName)").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Circle().fill(Color(hex: card.accentHex)).frame(width: 16, height: 16)
                        }
                    }
                    .onDelete { $0.map { store.cards[$0].id }.forEach(store.removeCard) }
                    Button("Add Custom Card") { showAddCard = true }
                }

                Section("Contacts (Fake Send / Request)") {
                    ForEach(store.contacts) { contact in
                        HStack {
                            Text(contact.initials).font(.caption.bold()).frame(width: 30, height: 30)
                                .background(Color.blue.opacity(0.15)).clipShape(Circle())
                            VStack(alignment: .leading) {
                                Text(contact.name).fontWeight(.medium)
                                Text(contact.cashtag).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete { $0.map { store.contacts[$0].id }.forEach(store.removeContact) }
                    Button("Add Contact") { showAddContact = true }
                }

                Section("Custom Purchases & Activity") {
                    ForEach(store.purchases) { tx in
                        VStack(alignment: .leading, spacing: 3) {
                            HStack {
                                Text(tx.merchantName).fontWeight(.medium)
                                Spacer()
                                Text(tx.amount, format: .currency(code: "USD")).monospacedDigit()
                            }
                            HStack {
                                Text("\(tx.kind.rawValue) · \(tx.status.rawValue)")
                                    .foregroundStyle(tx.status == .declined ? .red : .secondary)
                                if !tx.location.isEmpty { Text("· \(tx.location)").foregroundStyle(.secondary) }
                            }.font(.caption)
                            if let reason = tx.declineReason, !reason.isEmpty {
                                Text("Reason: \(reason)").font(.caption2).foregroundStyle(.red)
                            }
                        }
                    }
                    .onDelete { $0.map { store.purchases[$0].id }.forEach(store.deletePurchase) }
                    Button("Add Custom Purchase / Activity") { showAddPurchase = true }
                }

                Section {
                    Button("Reset All Debug Data", role: .destructive) { store.resetAll() }
                }
            }
            .navigationTitle("Debug Master")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } } }
            .sheet(isPresented: $showChangeBalance) {
                ChangeBalanceSheet(currentBalance: store.balance) { store.setBalance($0) }
            }
            .sheet(isPresented: $showAddCard) {
                AddCardSheet { store.addCard(label: $0, last4: $1, accentHex: $2, artworkName: $3) }
            }
            .sheet(isPresented: $showAddContact) {
                AddContactSheet { store.addContact(name: $0, cashtag: $1) }
            }
            .sheet(isPresented: $showAddPurchase) {
                AddPurchaseSheet(contacts: store.contacts) { kind, status, merchant, handle, category, location, last4, amount, date, reason, apply in
                    store.injectTransaction(kind: kind, status: status, merchantName: merchant, cashtagOrHandle: handle,
                                            category: category, location: location, cardLast4: last4, amount: amount,
                                            date: date, declineReason: reason, applyToBalance: apply)
                }
            }
        }
    }
}

private struct ChangeBalanceSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var text: String
    let onSave: (Double) -> Void
    init(currentBalance: Double, onSave: @escaping (Double) -> Void) {
        _text = State(initialValue: String(format: "%.2f", currentBalance))
        self.onSave = onSave
    }
    var body: some View {
        NavigationStack {
            Form {
                TextField("Enter any balance", text: $text).keyboardType(.numbersAndPunctuation)
                Button("Set to $0.00") { text = "0.00" }
            }
            .navigationTitle("Change Balance")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let cleaned = text.replacingOccurrences(of: "$", with: "").replacingOccurrences(of: ",", with: "")
                        if let v = Double(cleaned) { onSave(v); dismiss() }
                    }.fontWeight(.semibold)
                }
            }
        }
    }
}

private struct AddCardSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var label = ""; @State private var last4 = ""; @State private var hex = "#00E013"; @State private var art = "card_cash_green"
    let onAdd: (String, String, String, String) -> Void
    var body: some View {
        NavigationStack {
            Form {
                TextField("Card Label", text: $label)
                TextField("Last 4 Digits", text: $last4).keyboardType(.numberPad)
                TextField("Accent Hex", text: $hex)
                TextField("Asset Name", text: $art)
            }
            .navigationTitle("New Card")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add") { onAdd(label.isEmpty ? "Cash Card" : label, last4, hex, art); dismiss() }
                }
            }
        }
    }
}

private struct AddContactSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""; @State private var cashtag = "$"
    let onAdd: (String, String) -> Void
    var body: some View {
        NavigationStack {
            Form {
                TextField("Display Name", text: $name)
                TextField("$cashtag", text: $cashtag)
            }
            .navigationTitle("New Contact")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) { Button("Add") { onAdd(name, cashtag); dismiss() } }
            }
        }
    }
}

private struct AddPurchaseSheet: View {
    @Environment(\.dismiss) private var dismiss
    let contacts: [MockContact]
    @State private var kind: MockTransactionKind = .purchase
    @State private var status: MockTransactionStatus = .approved
    @State private var merchantName = ""; @State private var cashtagOrHandle = ""
    @State private var category = "Food & Drink"; @State private var location = "Elgin, SC"
    @State private var cardLast4 = "4242"; @State private var amountText = "19.99"
    @State private var date = Date(); @State private var declineReason = "Insufficient funds"
    @State private var applyToBalance = true
    let onCreate: (MockTransactionKind, MockTransactionStatus, String, String, String, String, String, Double, Date, String?, Bool) -> Void
    var body: some View {
        NavigationStack {
            Form {
                Picker("Type", selection: $kind) { ForEach(MockTransactionKind.allCases) { Text($0.rawValue).tag($0) } }
                Picker("Status", selection: $status) { ForEach(MockTransactionStatus.allCases) { Text($0.rawValue).tag($0) } }
                if !contacts.isEmpty {
                    Menu("Fill From Contact") {
                        ForEach(contacts) { c in
                            Button("\(c.name) (\(c.cashtag))") { merchantName = c.name; cashtagOrHandle = c.cashtag }
                        }
                    }
                }
                TextField("Merchant / Recipient", text: $merchantName)
                TextField("$cashtag or Handle", text: $cashtagOrHandle)
                TextField("Category", text: $category)
                TextField("Location", text: $location)
                TextField("Card Last 4", text: $cardLast4).keyboardType(.numberPad)
                TextField("Amount", text: $amountText).keyboardType(.decimalPad)
                DatePicker("Date", selection: $date)
                if status == .declined { TextField("Decline Reason", text: $declineReason) }
                Toggle("Update Balance", isOn: $applyToBalance)
            }
            .navigationTitle("Custom Purchase")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let cleaned = amountText.replacingOccurrences(of: "$", with: "").replacingOccurrences(of: ",", with: "")
                        onCreate(kind, status, merchantName.isEmpty ? "Merchant" : merchantName, cashtagOrHandle,
                                 category, location, cardLast4, Double(cleaned) ?? 0, date,
                                 status == .declined ? declineReason : nil, applyToBalance)
                        dismiss()
                    }
                }
            }
        }
    }
}
