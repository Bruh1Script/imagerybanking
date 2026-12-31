import SwiftUI

struct ProfileSettingsView: View {
    @Bindable var debugStore: DebugStore
    @Environment(\.dismiss) private var dismiss
    @State private var showDebugMaster = false

    private let rows: [(String, String, Bool)] = [
        ("Personal information", "person", true),
        ("Linked banks", "building.columns", true),
        ("Security", "lock.shield", false),
        ("Privacy", "hand.raised", false),
        ("Favorites", "star", false),
        ("Families", "person.2", false),
        ("Promos & invites", "sparkles", false),
        ("Shopping", "bag", false),
        ("Limits", "triangle.tophalf.filled", true),
        ("Passkeys", "key", false),
        ("Your devices", "desktopcomputer", false),
        ("Notifications", "bell", false),
        ("Themes", "paintpalette", false),
        ("Documents & statements", "doc.text", false),
        ("Support", "questionmark.circle", false)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 14) {
                        Text("K")
                            .font(.title.bold())
                            .foregroundStyle(.white)
                            .frame(width: 68, height: 68)
                            .background(CashTheme.avatarBlue)
                            .clipShape(Circle())
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Kahhim Watson")
                                .font(.title2.bold())
                            Text("$DeletedAccountlolbro")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.horizontal)

                    Text("Account & settings")
                        .font(.title3.bold())
                        .padding(.horizontal)

                    ForEach(rows, id: \.0) { title, icon, dot in
                        HStack(spacing: 14) {
                            Image(systemName: icon).frame(width: 24)
                            Text(title).font(.headline)
                            Spacer()
                            if dot {
                                Circle().fill(.red).frame(width: 8, height: 8)
                            }
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 6)
                    }

                    VStack(spacing: 12) {
                        Button("Create a business account") {}
                            .frame(maxWidth: .infinity).frame(height: 48)
                            .background(Color(.systemGray6)).clipShape(Capsule())
                        Button("Create a personal account") {}
                            .frame(maxWidth: .infinity).frame(height: 48)
                            .background(Color(.systemGray6)).clipShape(Capsule())
                        Button("Create a kid or teen account") {}
                            .frame(maxWidth: .infinity).frame(height: 48)
                            .background(Color(.systemGray6)).clipShape(Capsule())
                        Button("Sign out", role: .destructive) {}
                            .frame(maxWidth: .infinity).frame(height: 48)
                            .background(Color(.systemGray6)).clipShape(Capsule())

                        Button {
                            showDebugMaster = true
                        } label: {
                            HStack {
                                Image(systemName: "wrench.and.screwdriver.fill")
                                Text("Debug Master")
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(.secondary)
                            }
                            .fontWeight(.semibold)
                            .padding(.horizontal, 18)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color(.secondarySystemFill))
                            .clipShape(Capsule())
                        }
                        .foregroundStyle(.primary)
                    }
                    .padding(.horizontal)

                    Text("If you don't have a Cash App Card, a sponsored account, or sponsor an account, your Cash App and savings balances are not deposit products and therefore are not protected by FDIC pass-through insurance.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)
                }
                .padding(.bottom, 32)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(.black)
                            .frame(width: 36, height: 36)
                            .background(Color(.systemGray6))
                            .clipShape(Circle())
                    }
                }
            }
            .sheet(isPresented: $showDebugMaster) {
                DebugMasterSheet(store: debugStore)
            }
        }
    }
}
