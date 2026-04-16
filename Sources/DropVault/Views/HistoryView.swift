import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var store: VaultStore

    private let gridColumns = [
        GridItem(.adaptive(minimum: 260, maximum: 380), spacing: 14)
    ]

    var body: some View {
        VStack(spacing: 0) {
            SearchBarView()
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 8)

            headerBar

            if store.filteredItems.isEmpty {
                emptyState
            } else if store.viewMode == .grid {
                gridView
            } else {
                listView
            }
        }
        .frame(minWidth: 400)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.4))
    }

    // MARK: - Header

    private var headerBar: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(filterTitle)
                .font(.title2.bold())
            Spacer()
            Text("\(store.filteredItems.count) item\(store.filteredItems.count == 1 ? "" : "s")")
                .font(.system(size: 12))
                .foregroundStyle(.tertiary)
                .monospacedDigit()
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
    }

    // MARK: - Grid View

    private var gridView: some View {
        ScrollView {
            LazyVGrid(columns: gridColumns, spacing: 14) {
                ForEach(store.filteredItems) { item in
                    ItemCardView(item: item, isSelected: item.id == store.selectedItemID)
                        .onTapGesture { store.selectedItemID = item.id }
                        .id(item.id)
                }
            }
            .padding(16)
            .animation(.easeInOut(duration: 0.2), value: store.filteredItems.map(\.id))
        }
    }

    // MARK: - List View

    private var listView: some View {
        List(store.filteredItems, selection: $store.selectedItemID) { item in
            ItemListRow(item: item)
                .tag(item.id)
                .contextMenu {
                    Button("Copy") { store.copyItemToClipboard(item) }
                    Divider()
                    Button(item.isPinned ? "Unpin" : "Pin") { store.togglePin(item) }
                    Button(item.isFavorite ? "Unfavorite" : "Favorite") { store.toggleFavorite(item) }
                    Divider()
                    Button("Delete", role: .destructive) { store.deleteItem(item) }
                }
        }
        .listStyle(.inset(alternatesRowBackgrounds: true))
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: emptyStateIcon)
                .font(.system(size: 52, weight: .ultraLight))
                .foregroundStyle(.quaternary)

            VStack(spacing: 6) {
                Text(emptyStateTitle)
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.secondary)

                Text(emptyStateSubtitle)
                    .font(.callout)
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 280)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Helpers

    private var filterTitle: String {
        switch store.selectedFilter {
        case .all:             return "All Items"
        case .category(let c): return c.displayName
        case .pinned:          return "Pinned"
        case .favorites:       return "Favorites"
        case .recent:          return "Recent"
        case .shelf(let id):   return store.shelves.first { $0.id == id }?.name ?? "Shelf"
        case .trash:           return "Trash"
        }
    }

    private var emptyStateIcon: String {
        if !store.searchText.isEmpty { return "magnifyingglass" }
        switch store.selectedFilter {
        case .pinned:    return "pin.slash"
        case .favorites: return "heart.slash"
        case .recent:    return "clock"
        default:         return "clipboard"
        }
    }

    private var emptyStateTitle: String {
        if !store.searchText.isEmpty { return "No Results" }
        switch store.selectedFilter {
        case .pinned:    return "No Pinned Items"
        case .favorites: return "No Favorites"
        case .recent:    return "Nothing Recent"
        default:         return "No Items Yet"
        }
    }

    private var emptyStateSubtitle: String {
        if !store.searchText.isEmpty {
            return "Try a different search term or clear the filter"
        }
        switch store.selectedFilter {
        case .pinned:    return "Pin items to keep them at the top of your vault"
        case .favorites: return "Mark items as favorites for quick access"
        case .recent:    return "Items from the last 24 hours will appear here"
        default:         return "Copy something or drag content into DropVault to get started"
        }
    }
}

// MARK: - List Row

struct ItemListRow: View {
    let item: VaultItem

    var body: some View {
        HStack(spacing: 10) {
            categoryIcon
            titleColumn
            Spacer(minLength: 4)
            badgesColumn
            metaColumn
        }
        .padding(.vertical, 3)
    }

    private var categoryIcon: some View {
        Image(systemName: item.category.systemImage)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(item.category.color)
            .frame(width: 22, height: 22)
            .background(item.category.color.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 5))
    }

    private var titleColumn: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(item.title)
                .font(.system(size: 13, weight: .medium))
                .lineLimit(1)

            if let preview = item.previewText {
                Text(preview)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }

    private var badgesColumn: some View {
        HStack(spacing: 4) {
            if item.isPinned {
                Image(systemName: "pin.fill")
                    .font(.system(size: 9))
                    .foregroundStyle(.orange)
            }
            if item.isFavorite {
                Image(systemName: "heart.fill")
                    .font(.system(size: 9))
                    .foregroundStyle(.red)
            }
        }
    }

    private var metaColumn: some View {
        HStack(spacing: 8) {
            if let src = item.sourceApp {
                Text(src)
                    .font(.system(size: 10))
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
                    .frame(width: 60, alignment: .trailing)
            }

            Text(DVDateFormatter.timeAgo(item.createdAt))
                .font(.system(size: 10))
                .foregroundStyle(.tertiary)
                .frame(width: 55, alignment: .trailing)
        }
    }
}
