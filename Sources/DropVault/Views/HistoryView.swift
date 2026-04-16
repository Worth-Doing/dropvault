import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var store: VaultStore

    private let columns = [
        GridItem(.adaptive(minimum: 280, maximum: 400), spacing: 16)
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Search
            SearchBarView()
                .padding(.horizontal)
                .padding(.top, 12)
                .padding(.bottom, 8)

            // Header
            HStack {
                Text(filterTitle)
                    .font(.title2.bold())
                Spacer()
                Text("\(store.filteredItems.count) items")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal)
            .padding(.bottom, 8)

            // Grid
            if store.filteredItems.isEmpty {
                emptyState
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(store.filteredItems) { item in
                            ItemCardView(item: item)
                                .onTapGesture { store.selectedItemID = item.id }
                                .id(item.id)
                        }
                    }
                    .padding()
                    .animation(.easeInOut(duration: 0.2), value: store.filteredItems.map(\.id))
                }
            }
        }
        .frame(minWidth: 400)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.5))
    }

    // MARK: - Helpers

    private var filterTitle: String {
        switch store.selectedFilter {
        case .all:           return "All Items"
        case .category(let c): return c.displayName
        case .pinned:        return "Pinned"
        case .favorites:     return "Favorites"
        case .recent:        return "Recent"
        case .shelf(let id): return store.shelves.first { $0.id == id }?.name ?? "Shelf"
        case .trash:         return "Trash"
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "clipboard")
                .font(.system(size: 56, weight: .ultraLight))
                .foregroundStyle(.tertiary)
            Text("No items yet")
                .font(.title3)
                .foregroundStyle(.secondary)
            Text("Copy something or drag content into DropVault")
                .font(.caption)
                .foregroundStyle(.tertiary)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}
