import SwiftUI

struct SidebarView: View {
    @EnvironmentObject var store: VaultStore
    @State private var isAddingShelf = false
    @State private var newShelfName = ""
    @State private var newShelfIcon = "tray"
    @State private var renamingShelfID: UUID? = nil
    @State private var renamingText = ""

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
                    shelfRow(shelf)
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
        .safeAreaInset(edge: .bottom) {
            sidebarFooter
        }
        .sheet(isPresented: $isAddingShelf) {
            newShelfSheet
        }
        .onReceive(NotificationCenter.default.publisher(for: .showNewShelfSheet)) { _ in
            isAddingShelf = true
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

    // MARK: - Shelf Row

    @ViewBuilder
    private func shelfRow(_ shelf: Shelf) -> some View {
        HStack {
            if renamingShelfID == shelf.id {
                TextField("Shelf name", text: $renamingText)
                    .textFieldStyle(.plain)
                    .onSubmit {
                        if !renamingText.isEmpty {
                            store.renameShelf(shelf, name: renamingText)
                        }
                        renamingShelfID = nil
                    }
            } else {
                Label(shelf.name, systemImage: shelf.icon)
            }
            Spacer()
            let count = store.shelfItemCount(shelf.id)
            if count > 0 {
                Text("\(count)")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(.quaternary)
                    .clipShape(Capsule())
            }
        }
        .tag(SidebarFilter.shelf(shelf.id))
        .contextMenu {
            Button("Rename\u{2026}") {
                renamingText = shelf.name
                renamingShelfID = shelf.id
            }

            Menu("Change Icon") {
                ForEach(shelfIconOptions, id: \.self) { icon in
                    Button {
                        store.updateShelfIcon(shelf, icon: icon)
                    } label: {
                        Label(icon, systemImage: icon)
                    }
                }
            }

            Divider()

            Button("Delete Shelf", role: .destructive) {
                store.deleteShelf(shelf)
            }
        }
    }

    private var shelfIconOptions: [String] {
        ["tray", "folder", "star", "bookmark", "tag",
         "briefcase", "archivebox", "doc", "photo",
         "link", "globe", "terminal", "hammer"]
    }

    // MARK: - Sidebar Footer

    private var sidebarFooter: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(store.isMonitoring ? Color.green : Color.red.opacity(0.7))
                .frame(width: 6, height: 6)
            Text(store.isMonitoring ? "Monitoring" : "Paused")
                .font(.system(size: 10))
                .foregroundStyle(.tertiary)
            Spacer()
            Text("\(store.totalItemCount) items")
                .font(.system(size: 10))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    // MARK: - New Shelf Sheet

    private var newShelfSheet: some View {
        VStack(spacing: 16) {
            Text("New Shelf")
                .font(.headline)

            HStack(spacing: 12) {
                Menu {
                    ForEach(shelfIconOptions, id: \.self) { icon in
                        Button {
                            newShelfIcon = icon
                        } label: {
                            Label(icon, systemImage: icon)
                        }
                    }
                } label: {
                    Image(systemName: newShelfIcon)
                        .font(.system(size: 18))
                        .frame(width: 36, height: 36)
                        .background(.quaternary)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                TextField("Shelf name", text: $newShelfName)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit { createShelf() }
            }

            HStack {
                Button("Cancel") {
                    resetShelfSheet()
                }
                .keyboardShortcut(.cancelAction)

                Spacer()

                Button("Create") {
                    createShelf()
                }
                .buttonStyle(.borderedProminent)
                .disabled(newShelfName.trimmingCharacters(in: .whitespaces).isEmpty)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: 320)
    }

    private func createShelf() {
        let name = newShelfName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        store.createShelf(name: name, icon: newShelfIcon)
        resetShelfSheet()
    }

    private func resetShelfSheet() {
        newShelfName = ""
        newShelfIcon = "tray"
        isAddingShelf = false
    }
}
