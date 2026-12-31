import SwiftUI

enum CashTab: Int { case home = 0, pay = 1, activity = 2 }

struct ContentView: View {
    @State private var store = DebugStore()
    @State private var tab: CashTab = .home
    @State private var keypadText = ""
    @State private var showProfile = false
    @State private var showAddMoney = false
    @State private var showPayOptions = false

    private var keypadAmountDisplay: String { keypadText.isEmpty ? "$0" : "$\(keypadText)" }

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch tab {
                case .home: BankingHomeView(store: store, showProfile: $showProfile, showAddMoney: $showAddMoney)
                case .pay: keypadView
                case .activity: ActivityView(store: store, showProfile: $showProfile)
                }
            }.frame(maxWidth: .infinity, maxHeight: .infinity)

            bottomPillBar.padding(.horizontal, 28).padding(.bottom, 10)
        }
        .sheet(isPresented: $showProfile) { ProfileSettingsView(debugStore: store) }
        .sheet(isPresented: $showAddMoney) { AddMoneySheet(store: store) }
        .sheet(isPresented: $showPayOptions) { PayOptionsSheet(contacts: store.contacts) }
    }

    private var keypadView: some View {
        VStack(spacing: 24) {
            HStack {
                Image(systemName: "magnifyingglass").font(.headline).foregroundStyle(.black)
                    .frame(width: 40, height: 40).background(Color.black.opacity(0.12)).clipShape(Circle())
                Button { showPayOptions = true } label: {
                    Image(systemName: "qrcode.viewfinder").font(.headline).foregroundStyle(.black)
                        .frame(width: 40, height: 40).background(Color.black.opacity(0.12)).clipShape(Circle())
                }
                Spacer()
                Capsule().fill(Color.black.opacity(0.2)).frame(width: 48, height: 5)
                Spacer()
                Button { showProfile = true } label: {
                    Image(systemName: "person.fill").font(.headline).foregroundStyle(.white)
                        .frame(width: 40, height: 40).background(CashTheme.avatarBlue).clipShape(Circle())
                }
            }.padding(.horizontal)

            Spacer()
            Text(keypadAmountDisplay).font(.system(size: 72, weight: .bold)).foregroundStyle(.black).monospacedDigit()
            Spacer()

            let keys = [["1","2","3"],["4","5","6"],["7","8","9"],[".","0","<"]]
            VStack(spacing: 18) {
                ForEach(keys, id: \.self) { row in
                    HStack {
                        ForEach(row, id: \.self) { key in
                            Button { handleKey(key) } label: {
                                Text(key).font(.system(size: 28, weight: .medium)).foregroundStyle(.black)
                                    .frame(maxWidth: .infinity).frame(height: 52)
                            }
                        }
                    }
                }
            }.padding(.horizontal, 24)

            HStack(spacing: 12) {
                Button("Get paid") { showPayOptions = true }.font(.headline).foregroundStyle(.black)
                    .frame(maxWidth: .infinity).frame(height: 50).background(Color.black.opacity(0.12)).clipShape(Capsule())
                Button("Pay") { showPayOptions = true }.font(.headline).foregroundStyle(.black)
                    .frame(maxWidth: .infinity).frame(height: 50).background(Color.black.opacity(0.12)).clipShape(Capsule())
            }.padding(.horizontal).padding(.bottom, 86)
        }.padding(.top, 8).background(CashTheme.cashGreen)
    }

    private var bottomPillBar: some View {
        HStack {
            tabButton(.home, icon: "building.columns.fill", badge: 1)
            Spacer()
            tabButton(.pay, icon: "dollarsign", badge: nil)
            Spacer()
            tabButton(.activity, icon: "clock.fill", badge: nil)
        }
        .padding(.horizontal, 22).padding(.vertical, 10)
        .background(tab == .pay ? CashTheme.neonGreen.opacity(0.95) : Color(.systemGray6).opacity(0.96))
        .clipShape(Capsule()).overlay(Capsule().stroke(Color.black.opacity(0.08), lineWidth: 1))
    }

    private func tabButton(_ target: CashTab, icon: String, badge: Int?) -> some View {
        Button { tab = target } label: {
            ZStack(alignment: .topTrailing) {
                Image(systemName: icon).font(.system(size: 20, weight: .semibold)).foregroundStyle(.black)
                    .padding(.horizontal, 18).padding(.vertical, 8)
                    .background(tab == target ? Color.black.opacity(0.08) : Color.clear).clipShape(Capsule())
                if let badge {
                    Text("\(badge)").font(.caption2.bold()).foregroundStyle(.white).frame(width: 18, height: 18)
                        .background(Color.red).clipShape(Circle()).offset(x: -10, y: 2)
                }
            }
        }
    }

    private func handleKey(_ key: String) {
        if key == "<" { if !keypadText.isEmpty { keypadText.removeLast() } }
        else if key == "." { if !keypadText.contains(".") { keypadText = keypadText.isEmpty ? "0." : keypadText + "." } }
        else if keypadText.count < 9 { keypadText += key }
    }
}
