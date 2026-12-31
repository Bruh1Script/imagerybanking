import SwiftUI

struct ContentView: View {
    @State private var store = DebugStore()
    @State private var showCashDetail = false
    @State private var showOrders = false
    @State private var showDebugMaster = false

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
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(.primary)
                        .frame(width: 48, height: 48)
                        .liquidGlassCircle()
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
            }
        }
        .sheet(isPresented: $showCashDetail) {
            AppleCashDetailView(store: store)
        }
        .sheet(isPresented: $showOrders) {
            OrdersListView(store: store)
        }
        .sheet(isPresented: $showDebugMaster) {
            DebugMasterSheet(store: store)
        }
    }

    private var walletHeader: some View {
        HStack {
            Text("Wallet")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(.primary)
            Spacer()
            HStack(spacing: 10) {
                Button { showDebugMaster = true } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(.primary)
                        .frame(width: 44, height: 44)
                        .liquidGlassCircle()
                }
                HStack(spacing: 18) {
                    Button { showOrders = true } label: {
                        Image(systemName: "shippingbox")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(.primary)
                    }
                    Menu {
                        Button("Debug Master", systemImage: "wrench.and.screwdriver") {
                            showDebugMaster = true
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.primary)
                    }
                }
                .padding(.horizontal, 16)
                .frame(height: 44)
                .liquidGlassCapsule()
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
        ZStack(alignment: .topTrailing) {
            Image("AppleCashCard")
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 224)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            if showBalance {
                Text(balance, format: .currency(code: "USD"))
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .monospacedDigit()
                    .padding(18)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 224)
        .shadow(color: .black.opacity(0.16), radius: 10, y: 4)
    }
}

private struct AppleCashDetailView: View {
    @Bindable var store: DebugStore
    @Environment(\.dismiss) private var dismiss
    @State private var showSendOrRequest = false
    @State private var showCardDetails = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(.primary)
                                .frame(width: 44, height: 44)
                                .liquidGlassCircle()
                        }
                        Spacer()
                        HStack(spacing: 18) {
                            Image(systemName: "creditcard.and.123")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundStyle(.primary)
                            Menu {
                                Button("Add Money", systemImage: "dollarsign.circle") { }
                                Button("Transfer to Bank", systemImage: "arrow.forward.to.line") { }
                                Button("Recurring Payments", systemImage: "arrow.triangle.2.circlepath.circle") { }
                                Button("Card Details", systemImage: "info.circle") {
                                    showCardDetails = true
                                }
                                Button("Notifications", systemImage: "bell") { }
                            } label: {
                                Image(systemName: "ellipsis")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(.primary)
                            }
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 44)
                        .liquidGlassCapsule()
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
                        Button { showSendOrRequest = true } label: {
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
            .navigationDestination(isPresented: $showCardDetails) {
                AppleCashCardDetailsView(store: store)
            }
        }
        .sheet(isPresented: $showSendOrRequest) {
            SendOrRequestSheet(contacts: store.contacts)
        }
    }
}

private struct SendOrRequestSheet: View {
    let contacts: [MockContact]
    @Environment(\.dismiss) private var dismiss
    @State private var recipient = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(Color.white.opacity(0.15))
                        .clipShape(Circle())
                }
                Spacer()
                Text("Send or Request")
                    .font(.headline)
                    .foregroundStyle(.white)
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "checkmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(recipient.isEmpty ? .gray : .white)
                        .frame(width: 36, height: 36)
                        .background(Color.white.opacity(0.15))
                        .clipShape(Circle())
                }
            }

            HStack {
                Text("To:")
                    .foregroundStyle(.gray)
                TextField("", text: $recipient)
                    .foregroundStyle(.white)
                Button { } label: {
                    Image(systemName: "plus")
                        .foregroundStyle(.white)
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 44)
            .background(Color.white.opacity(0.12))
            .clipShape(Capsule())

            Text("Recents")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)

            if !contacts.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(contacts) { contact in
                            VStack(spacing: 6) {
                                Circle()
                                    .fill(Color.white.opacity(0.2))
                                    .frame(width: 52, height: 52)
                                    .overlay(
                                        Text(String(contact.name.prefix(1)).uppercased())
                                            .font(.headline)
                                            .foregroundStyle(.white)
                                    )
                                Text(contact.name)
                                    .font(.caption)
                                    .foregroundStyle(.white)
                            }
                        }
                    }
                }
            }

            Divider().overlay(Color.white.opacity(0.15))

            VStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.blue)
                    .frame(width: 60, height: 60)
                    .overlay(
                        Image(systemName: "dollarsign")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(.white)
                    )
                Text("Tap to\nCash")
                    .font(.caption2)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
            }
            .padding(.leading, 8)

            Spacer()
        }
        .padding()
        .background(Color(white: 0.08).ignoresSafeArea())
        .preferredColorScheme(.dark)
    }
}

private struct AppleCashCardDetailsView: View {
    @Bindable var store: DebugStore
    @State private var acceptAutomatically = false

    var body: some View {
        List {
            Section {
                VStack(spacing: 8) {
                    Image("AppleCashCard")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 112)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    Text("Apple Cash")
                        .font(.title2.bold())
                    Text("Payment Card")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 16) {
                        Image(systemName: "phone.fill")
                            .frame(width: 42, height: 42)
                            .background(Color(.systemGray5))
                            .clipShape(Circle())
                        Image(systemName: "safari.fill")
                            .frame(width: 42, height: 42)
                            .background(Color(.systemGray5))
                            .clipShape(Circle())
                    }
                    .padding(.top, 4)
                }
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            }

            Section {
                NavigationLink("Card Information") { Text("Apple Cash Virtual Card") }
            }

            Section {
                HStack {
                    Text("Balance")
                    Spacer()
                    Text(store.balance, format: .currency(code: "USD"))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            } footer: {
                Text("Your balance can be used to send money or make purchases with Apple Pay.")
            }

            Section {
                Button("Add Money") { }
                Button("Transfer to Bank") { }
            }

            Section {
                Button("Set Up Auto Reload") { }
            } footer: {
                Text("Automatically add money to your Apple Cash card when the balance is running low.")
            }

            Section("Accepting Payments") {
                Button {
                    acceptAutomatically = true
                } label: {
                    HStack {
                        Text("Automatically Accept Payments").foregroundStyle(.primary)
                        Spacer()
                        if acceptAutomatically { Image(systemName: "checkmark").foregroundStyle(.blue) }
                    }
                }
                Button {
                    acceptAutomatically = false
                } label: {
                    HStack {
                        Text("Manually Accept Payments").foregroundStyle(.primary)
                        Spacer()
                        if !acceptAutomatically { Image(systemName: "checkmark").foregroundStyle(.blue) }
                    }
                }
            }

            Section {
                HStack(spacing: 12) {
                    Circle()
                        .fill(Color.indigo.opacity(0.65))
                        .frame(width: 34, height: 34)
                        .overlay(Text("KW").font(.caption.bold()).foregroundStyle(.white))
                    Text("Kahhim Watson")
                }
            } header: {
                Text("Tap to Cash Name Disclosure")
            } footer: {
                Text("When sending or receiving via Tap to Cash your first name is shared. You can also include last name and photo.")
            }

            Section {
                NavigationLink("Bank Account") { Text("No Bank Account Linked") }
            }

            Section {
                NavigationLink("Preauthorized Payments") { Text("No Preauthorized Payments") }
            } footer: {
                Text("Merchants you’ve set up to automatically charge this payment card.")
            }

            Section {
                HStack {
                    Text("Express Transit")
                    Spacer()
                    Text("Off").foregroundStyle(.secondary)
                }
                Button("Express Transit Settings") { }
            }

            Section("Billing Address") {
                NavigationLink("Billing Address") { Text("Billing Address") }
            }

            Section {
                Button("Request Transaction Statement") { }
            }

            Section {
                Button("Privacy Policy") { }
                Button("Terms and Conditions") { }
            }
        }
        .listStyle(.insetGrouped)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct OrdersListView: View {
    @Bindable var store: DebugStore
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            List {
                if store.orders.isEmpty {
                    Text("No orders yet.")
                        .foregroundStyle(.secondary)
                } else {
                    Section("2026") {
                        ForEach(store.orders) { order in
                            NavigationLink {
                                OrderDetailView(order: order)
                            } label: {
                                HStack(spacing: 12) {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color.black)
                                        .frame(width: 40, height: 40)
                                        .overlay(
                                            Image(systemName: "shippingbox.fill")
                                                .foregroundStyle(.white)
                                        )
                                    VStack(alignment: .leading) {
                                        Text(order.orderDate, format: .dateTime.month(.wide))
                                            .font(.headline)
                                        Text(order.merchantName)
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Orders")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                    }
                }
            }
        }
    }
}

private struct OrderDetailView: View {
    let order: MockOrder

    var body: some View {
        List {
            Section {
                VStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.blue.opacity(0.25))
                        .frame(width: 64, height: 64)
                        .overlay(
                            Image(systemName: "building.2.fill")
                                .font(.title2)
                                .foregroundStyle(.white)
                        )
                    Text(order.merchantName)
                        .font(.title2.bold())
                    Text("Ordered \(order.orderDate.formatted(.dateTime.month(.defaultDigits).day(.defaultDigits).year(.defaultDigits)))")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            }

            Section {
                Text(order.status)
                    .font(.headline)
            }

            Section {
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(.systemGray5))
                        .frame(width: 48, height: 48)
                        .overlay(Image(systemName: "shippingbox"))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(order.itemName).font(.headline)
                        Text("Qty. \(order.quantity) • \(order.price.formatted(.currency(code: "USD")))")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Order ID").font(.caption).foregroundStyle(.secondary)
                    Text(order.orderID).font(.body.weight(.medium))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Email Address").font(.caption).foregroundStyle(.secondary)
                    Text(order.email).font(.body.weight(.medium))
                }
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Order Total").font(.caption).foregroundStyle(.secondary)
                        Text(order.price, format: .currency(code: "USD")).font(.body.weight(.medium))
                    }
                    Spacer()
                    Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
                }
            }

            Section {
                Button("Manage Order") { }
                Button("Email This Merchant") { }
                Button("Visit Merchant Website") { }
            }
        }
        .listStyle(.insetGrouped)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private extension View {
    func liquidGlassCircle() -> some View {
        self
            .background(.ultraThinMaterial, in: Circle())
            .overlay(Circle().stroke(Color.white.opacity(0.6), lineWidth: 0.8))
            .shadow(color: .black.opacity(0.1), radius: 6, y: 2)
    }

    func liquidGlassCapsule() -> some View {
        self
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(0.6), lineWidth: 0.8))
            .shadow(color: .black.opacity(0.1), radius: 6, y: 2)
    }
}
