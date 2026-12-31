import SwiftUI

@main
struct ImageryBankingApp: App {
    @StateObject private var ledger = BankLedger()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(ledger)
                .preferredColorScheme(.light)
        }
    }
}
