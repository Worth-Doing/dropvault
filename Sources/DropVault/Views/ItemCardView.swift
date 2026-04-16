import SwiftUI
import AppKit

struct ItemCardView: View {
    let item: VaultItem
    let isSelected: Bool
    @EnvironmentObject var store: VaultStore
    @State private var isHovered = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            headerRow
            contentPreview
            titleRow

            if isHovered {
                quickActions
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .padding(14)
        .background {
            RoundedRectangle(cornerRadius: 14)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(isHovered ? 0.14 : 0.06),
                        radius: isHovered ? 10 : 5,
                        y: isHovered ? 3 : 1)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(
                    isSelected ? Color.accentColor.opacity(0.6) :
                    isHovered  ? Color.white.opacity(0.18) :
                                 Color.white.opacity(0.08),
                    lineWidth: isSelected ? 2 : 1
                )
        }
        .scaleEffect(isHovered ? 1.015 : 1.0)
        .onHover { h in
            withAnimation(.easeOut(duration: 0.2)) { isHovered = h }
        }
        .contextMenu { contextMenuItems }
    }

    // MARK: - Header

    private var headerRow: some View {
        HStack(spacing: 8) {
            Image(systemName: item.category.systemImage)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(item.category.color)
                .frame(width: 22, height: 22)
                .background(item.category.color.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 5))

            if let src = item.sourceApp {
                Text(src)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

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

            Text(DVDateFormatter.timeAgo(item.createdAt))
                .font(.system(size: 10))
                .foregroundStyle(.tertiary)
        }
    }

    // MARK: - Title

    private var titleRow: some View {
        Text(item.title)
            .font(.system(size: 13, weight: .medium))
            .lineLimit(2)
            .foregroundStyle(.primary)
    }

    // MARK: - Content Preview

    @ViewBuilder
    private var contentPreview: some View {
        switch item.category {
        case .images: imagePreview
        case .colors: colorPreview
        case .code:   codePreview
        case .links:  linkPreview
        default:      textPreview
        }
    }

    @ViewBuilder
    private var imagePreview: some View {
        if let path = item.imageAssetPath,
           let data = PersistenceManager.shared.loadImageAsset(path: path),
           let nsImg = NSImage(data: data) {
            Image(nsImage: nsImg)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(maxHeight: 120)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        } else if let url = item.fileURL, let nsImg = NSImage(contentsOf: url) {
            Image(nsImage: nsImg)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(maxHeight: 120)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    @ViewBuilder
    private var colorPreview: some View {
        if let text = item.rawText {
            HStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(hex: text))
                    .frame(width: 36, height: 36)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .strokeBorder(.white.opacity(0.25), lineWidth: 1)
                    )
                Text(text)
                    .font(.system(size: 13, design: .monospaced))
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private var codePreview: some View {
        if let text = item.previewText {
            Text(text)
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(.secondary)
                .lineLimit(5)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
                .background(Color(nsColor: .textBackgroundColor).opacity(0.4))
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    @ViewBuilder
    private var linkPreview: some View {
        if let url = item.linkURL {
            HStack(spacing: 8) {
                Image(systemName: "globe")
                    .font(.system(size: 13))
                    .foregroundStyle(.blue)
                Text(url.host ?? url.absoluteString)
                    .font(.system(size: 12))
                    .foregroundStyle(.blue)
                    .lineLimit(1)
            }
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.blue.opacity(0.06))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    @ViewBuilder
    private var textPreview: some View {
        if let text = item.previewText {
            Text(text)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .lineLimit(4)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Quick Actions

    private var quickActions: some View {
        HStack(spacing: 8) {
            actionButton("doc.on.clipboard", tip: "Copy") { store.copyItemToClipboard(item) }
            actionButton(item.isPinned ? "pin.slash" : "pin",
                         tip: item.isPinned ? "Unpin" : "Pin") { store.togglePin(item) }
            actionButton(item.isFavorite ? "heart.slash" : "heart",
                         tip: item.isFavorite ? "Unfavorite" : "Favorite") { store.toggleFavorite(item) }

            if item.linkURL != nil {
                actionButton("safari", tip: "Open in Browser") {
                    if let url = item.linkURL { NSWorkspace.shared.open(url) }
                }
            }

            Spacer()
            actionButton("trash", tip: "Delete") { store.deleteItem(item) }
                .tint(.red)
        }
    }

    private func actionButton(_ icon: String, tip: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .frame(width: 26, height: 26)
                .background(.quaternary)
                .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(.plain)
        .help(tip)
    }

    // MARK: - Context Menu

    @ViewBuilder
    private var contextMenuItems: some View {
        Button("Copy") { store.copyItemToClipboard(item) }

        if let url = item.linkURL {
            Button("Open in Browser") { NSWorkspace.shared.open(url) }
        }

        if let url = item.fileURL {
            Button("Reveal in Finder") { NSWorkspace.shared.activateFileViewerSelecting([url]) }
        }

        Divider()
        Button(item.isPinned ? "Unpin" : "Pin") { store.togglePin(item) }
        Button(item.isFavorite ? "Unfavorite" : "Favorite") { store.toggleFavorite(item) }

        if !store.shelves.isEmpty {
            Divider()
            Menu("Move to Shelf") {
                ForEach(store.shelves) { shelf in
                    Button(shelf.name) { store.moveToShelf(item, shelfID: shelf.id) }
                }
                if item.shelfID != nil {
                    Divider()
                    Button("Remove from Shelf") { store.moveToShelf(item, shelfID: nil) }
                }
            }
        }

        Divider()
        Button("Delete", role: .destructive) { store.deleteItem(item) }
    }
}
