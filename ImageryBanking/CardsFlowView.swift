import SwiftUI
import PhotosUI

struct MockTransaction: Identifiable {
    let id = UUID()
    let merchant: String
    let dateLabel: String
    let amount: Double
}

struct MercuryCard: Identifiable {
    let id = UUID()
    let bankName: String
    let network: String
    let lastFour: String
    let expiry: String
    let cvv: String
    let photoData: Data?
    var isVerified: Bool
    var transactions: [MockTransaction]
}

@MainActor
final class CardsStore: ObservableObject {
    @Published var cards: [MercuryCard] = []
    @Published var selectedCardID: UUID?

    func addPendingCard(
        bankName: String,
        network: String,
        cardNumber: String,
        expiry: String,
        cvv: String,
        photoData: Data?
    ) -> UUID {
        let digits = cardNumber.filter(\.isNumber)
        let lastFour = String(digits.suffix(4)).padding(toLength: 4, withPad: "•", startingAt: 0)
        let cleanBank = bankName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "Mercury Partner Bank"
            : bankName.trimmingCharacters(in: .whitespacesAndNewlines)

        let card = MercuryCard(
            bankName: cleanBank,
            network: network,
            lastFour: lastFour,
            expiry: expiry.isEmpty ? "12/29" : expiry,
            cvv: cvv.isEmpty ? "000" : cvv,
            photoData: photoData,
            isVerified: false,
            transactions: []
        )
        cards.insert(card, at: 0)
        selectedCardID = card.id
        return card.id
    }

    func markVerified(cardID: UUID) {
        guard let idx = cards.firstIndex(where: { $0.id == cardID }) else { return }
        cards[idx].isVerified = true
        selectedCardID = cardID
    }
}

struct CardsView: View {
    @ObservedObject var store: CardsStore
    let isDark: Bool
    @State private var showAddCard = false

    var body: some View {
        NavigationStack {
            ScrollView {
                if store.cards.isEmpty {
                    VStack(spacing: 14) {
                        Image(systemName: "creditcard")
                            .font(.system(size: 36, weight: .light))
                            .foregroundStyle(.secondary)
                        Text("No Cards Added")
                            .font(.headline)
                            .foregroundStyle(isDark ? .white : .black)
                        Text("Tap + in the top-right corner to add and verify a card.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(32)
                    .background(liquidGlassCard(cornerRadius: 22))
                    .padding(18)
                    .padding(.top, 48)
                } else {
                    VStack(spacing: 18) {
                        ForEach(store.cards) { card in
                            VStack(alignment: .leading, spacing: 14) {
                                cardArtwork(card)

                                HStack {
                                    Text(card.isVerified ? "Verified Card By \(card.bankName)" : "Pending Verification")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(card.isVerified ? Color.mint : Color.orange)
                                    Spacer()
                                    Text("•••• \(card.lastFour)")
                                        .font(.caption.monospacedDigit())
                                        .foregroundStyle(.secondary)
                                }

                                VStack(alignment: .leading, spacing: 10) {
                                    Text("Transactions")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(isDark ? .white : .black)

                                    if card.transactions.isEmpty {
                                        Text("No transactions yet.")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                            .padding(.vertical, 4)
                                    } else {
                                        ForEach(card.transactions) { tx in
                                            HStack {
                                                VStack(alignment: .leading, spacing: 2) {
                                                    Text(tx.merchant)
                                                        .font(.subheadline.weight(.medium))
                                                    Text(tx.dateLabel)
                                                        .font(.caption)
                                                        .foregroundStyle(.secondary)
                                                }
                                                Spacer()
                                                Text(tx.amount >= 0 ? String(format: "+$%.2f", tx.amount) : String(format: "-$%.2f", abs(tx.amount)))
                                                    .font(.subheadline.weight(.semibold).monospacedDigit())
                                                    .foregroundStyle(tx.amount >= 0 ? Color.mint : (isDark ? .white : .black))
                                            }
                                            .padding(.vertical, 4)
                                        }
                                    }
                                }
                                .padding(14)
                                .background(liquidGlassCard(cornerRadius: 18))
                            }
                        }
                    }
                    .padding(16)
                    .padding(.bottom, 96)
                }
            }
            .navigationTitle("Cards")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddCard = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .bold))
                            .frame(width: 36, height: 36)
                            .background(
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [
                                                Color.white.opacity(isDark ? 0.24 : 0.72),
                                                Color.cyan.opacity(isDark ? 0.14 : 0.28)
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white.opacity(0.65), lineWidth: 1)
                                    )
                            )
                            .foregroundStyle(isDark ? .white : .black)
                    }
                    .accessibilityLabel("Add Card")
                }
            }
            .fullScreenCover(isPresented: $showAddCard) {
                AddCardFlowView(store: store, isDark: isDark) {
                    showAddCard = false
                }
            }
        }
    }

    @ViewBuilder
    private func cardArtwork(_ card: MercuryCard) -> some View {
        ZStack(alignment: .bottomLeading) {
            if let data = card.photoData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                Image("MercuryLogo")
                    .resizable()
                    .scaledToFill()
            }

            LinearGradient(
                colors: [Color.black.opacity(0.15), Color.black.opacity(0.72)],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(card.bankName.uppercased())
                        .font(.caption.weight(.bold))
                    Spacer()
                    Text(card.network.uppercased())
                        .font(.caption.weight(.bold))
                }
                Spacer()
                Text("•••• •••• •••• \(card.lastFour)")
                    .font(.title3.weight(.semibold).monospacedDigit())
                Text("EXP \(card.expiry)")
                    .font(.caption2.monospacedDigit())
                    .opacity(0.85)
            }
            .foregroundStyle(.white)
            .padding(18)
        }
        .frame(height: 196)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.white.opacity(0.45), lineWidth: 1)
        )
    }

    private func liquidGlassCard(cornerRadius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(isDark ? 0.14 : 0.62),
                        Color.cyan.opacity(isDark ? 0.06 : 0.16)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.45), lineWidth: 1)
            )
    }
}

struct AddCardFlowView: View {
    @ObservedObject var store: CardsStore
    let isDark: Bool
    let onFinish: () -> Void

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var cardNumber = ""
    @State private var expiry = ""
    @State private var securityCode = ""
    @State private var network = "Visa"
    @State private var bankName = ""
    @State private var pendingCardID: UUID?
    @State private var navigateToVerify = false

    private let networks = ["Visa", "Mastercard", "American Express", "Discover"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        photoPickerLabel
                    }
                    .onChange(of: selectedPhoto) { _, newItem in
                        Task {
                            photoData = try? await newItem?.loadTransferable(type: Data.self)
                        }
                    }

                    fieldBox(title: "Card Number", placeholder: "4532 •••• •••• 8821", text: $cardNumber, keyboard: .numberPad)

                    HStack(spacing: 12) {
                        fieldBox(title: "Expire Date", placeholder: "MM/YY", text: $expiry, keyboard: .numbersAndPunctuation)
                        fieldBox(title: "Security Code", placeholder: "CVV", text: $securityCode, keyboard: .numberPad)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Network")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Picker("Network", selection: $network) {
                            ForEach(networks, id: \.self) { item in
                                Text(item).tag(item)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(14)
                    .background(glassBox(radius: 16))

                    fieldBox(title: "Bank Name", placeholder: "e.g. Chase, Bank of America", text: $bankName, keyboard: .default)

                    Button {
                        let id = store.addPendingCard(
                            bankName: bankName,
                            network: network,
                            cardNumber: cardNumber,
                            expiry: expiry,
                            cvv: securityCode,
                            photoData: photoData
                        )
                        pendingCardID = id
                        navigateToVerify = true
                    } label: {
                        Text("Save & Verify Card")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(Color.blue.opacity(0.85))
                            )
                            .foregroundStyle(.white)
                    }
                    .padding(.top, 6)
                }
                .padding(16)
            }
            .navigationTitle("New Card")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { onFinish() }
                }
            }
            .navigationDestination(isPresented: $navigateToVerify) {
                VerifyCardView(
                    bankName: bankName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        ? "Mercury Partner Bank"
                        : bankName.trimmingCharacters(in: .whitespacesAndNewlines),
                    isDark: isDark
                ) {
                    if let id = pendingCardID {
                        store.markVerified(cardID: id)
                    }
                    onFinish()
                }
            }
        }
    }

    @MainActor
    @ViewBuilder
    private var photoPickerLabel: some View {
        let currentPhoto = photoData
        ZStack {
            if let currentPhoto, let uiImage = UIImage(data: currentPhoto) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                VStack(spacing: 8) {
                    Image(systemName: "camera.viewfinder")
                        .font(.title2)
                    Text("Add Card Photo")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(isDark ? .white : .black)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 170)
        .background(glassBox(radius: 20))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func fieldBox(title: String, placeholder: String, text: Binding<String>, keyboard: UIKeyboardType) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            TextField(placeholder, text: text)
                .keyboardType(keyboard)
        }
        .padding(14)
        .background(glassBox(radius: 16))
    }

    @MainActor
    private func glassBox(radius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(Color.white.opacity(isDark ? 0.12 : 0.65))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(Color.white.opacity(0.45), lineWidth: 1)
            )
    }
}

struct VerifyCardView: View {
    let bankName: String
    let isDark: Bool
    let onComplete: () -> Void

    @State private var isChecking = true

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: isChecking ? "shield.lefthalf.filled" : "checkmark.seal.fill")
                .font(.system(size: 56))
                .foregroundStyle(isChecking ? Color.cyan : Color.mint)

            Text(isChecking ? "Verifying Card..." : "Verified Card By \(bankName)")
                .font(.title3.weight(.bold))
                .multilineTextAlignment(.center)
                .foregroundStyle(isDark ? .white : .black)

            Text("Card status is updated.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Spacer()

            Button {
                onComplete()
            } label: {
                Text("Continue to Cards")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(isChecking ? Color.gray.opacity(0.45) : Color.mint)
                    )
                    .foregroundStyle(.white)
            }
            .disabled(isChecking)
        }
        .padding(24)
        .navigationBarBackButtonHidden(true)
        .task {
            try? await Task.sleep(for: .seconds(1.2))
            isChecking = false
        }
    }
}
