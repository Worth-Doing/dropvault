import SwiftUI

struct SidebarView: View {
    @EnvironmentObject var store: VaultStore
    @State private var isAddingShelf = false
    @State private var newShelfName = ""

    var body: some View {
        List(selection: $store.selectedFilter) {
            Section("Library") {
                row("All Items", icon: "square.grid.2x2", filter: .all, count: store.totalItemCount)
                row("Recent",    icon: "clock",           filter: .recent, count: nil)
                row("Pinned",    icon: "pin",             filter: .pinned, count: store.pinnedCount)
                row("Favorites", icon: "heart",           filter: .favorites, count: store.favoritesCount)
            }

            Section("Categories") {
                ForEach(VaultCategory.allCases) { cat in
                    row(cat.displayName, icon: cat.systemImage,
                        filter: .category(cat),
                        count: store.itemCountByCategory[cat])
                }
            }

            Section("Shelves") {
                ForEach(store.shelves) { shelf in
                    row(shelf.name, icon: shelf.icon,
                        filter: .shelf(shelf.id),
                        count: store.items.filter { $0.shelfID == shelf.id }.count)
                }

                Button { isAddingShelf = true } label: {
                    Label("New Shelf", systemImage: "plus")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .listStyle(.sidebar)
        .frame(minWidth: 200)
        .sheet(isPresented: $isAddingShelf) {
            newShelfSheet
        }
    }

    // MARK: - Sidebar Row

    @ViewBuilder
    private func row(_ label: String, icon: String, filter: SidebarFilter, count: Int?) -> some View {
        HStack {
            Label(label, systemImage: icon)
            Spacer()
            if let c = count, c > 0 {
                Text("\(c)")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(.quaternary)
                    .clipShape(Capsule())
            }
        }
        .tag(filter)
    }

    // MARK: - New Shelf Sheet

    private var newShelfSheet: some View {
        VStack(spacing: 16) {
            Text("New Shelf").font(.headline)
            TextField("Shelf name", text: $newShelfName)
                .textFieldStyle(.roundedBorder)
            HStack {
                Button("Cancel") {
                    newShelfName = ""
                    isAddingShelf = false
                }
                Spacer()
                Button("Create") {
                    guard !newShelfName.isEmpty else { return }
                    store.createShelf(name: newShelfName)
                    newShelfName = ""
                    isAddingShelf = false
                }
                .buttonStyle(.borderedProminent)
                .disabled(newShelfName.isEmpty)
            }
        }
        .padding()
        .frame(width: 300)
    }
}
