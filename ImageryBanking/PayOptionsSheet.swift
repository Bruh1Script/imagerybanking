import SwiftUI

struct PayOptionsSheet: View {
    let contacts: [MockContact]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Label("Request on Cash App", systemImage: "dollarsign.circle")
                    Label("Share a link", systemImage: "link")
                    Label("Show QR", systemImage: "qrcode")
                    Label("Start a pool with a group", systemImage: "person.3")
                }

                if !contacts.isEmpty {
                    Section("Saved Contacts") {
                        ForEach(contacts) { c in
                            HStack {
                                Text(c.initials)
                                    .font(.caption.bold())
                                    .frame(width: 30, height: 30)
                                    .background(Color.blue.opacity(0.15))
                                    .clipShape(Circle())
                                VStack(alignment: .leading) {
                                    Text(c.name).fontWeight(.medium)
                                    Text(c.cashtag).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Pay & Request")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}
