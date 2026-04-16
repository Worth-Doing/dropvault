import SwiftUI
import AppKit

struct ItemCardView: View {
    let item: VaultItem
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
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(isHovered ? 0.15 : 0.08),
                        radius: isHovered ? 12 : 6,
                        y: isHovered ? 4 : 2)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(.white.opacity(isHovered ? 0.2 : 0.1), lineWidth: 1)
        }
        .scaleEffect(isHovered ? 1.02 : 1.0)
        .onHover { h in
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { isHovered = h }
        }
        .contextMenu { contextMenuItems }
    }

    // MARK: - Header

    private var headerRow: some View {
        HStack(spacing: 8) {
            Image(systemName: item.category.systemImage)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(categoryColor)
                .frame(width: 24, height: 24)
                .background(categoryColor.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 6))

            if let src = item.sourceApp {
                Text(src)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            if item.isPinned {
                Image(systemName: "pin.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(.orange)
            }
            if item.isFavorite {
                Image(systemName: "heart.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(.red)
            }

            Text(timeAgo(item.createdAt))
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
                .clipShape(RoundedRectangle(cornerRadius: 10))
        } else if let url = item.fileURL, let nsImg = NSImage(contentsOf: url) {
            Image(nsImage: nsImg)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(maxHeight: 120)
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }

    @ViewBuilder
    private var colorPreview: some View {
        if let text = item.rawText {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(parseHexColor(text))
                    .frame(width: 40, height: 40)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(.white.opacity(0.3), lineWidth: 1)
                    )
                Text(text)
                    .font(.system(size: 14, design: .monospaced))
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
                .lineLimit(6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
                .background(Color(nsColor: .textBackgroundColor).opacity(0.5))
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    @ViewBuilder
    private var linkPreview: some View {
        if let url = item.linkURL {
            HStack(spacing: 8) {
                Image(systemName: "globe")
                    .font(.system(size: 14))
                    .foregroundStyle(.blue)
                Text(url.host ?? url.absoluteString)
                    .font(.system(size: 12))
                    .foregroundStyle(.blue)
                    .lineLimit(1)
            }
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.blue.opacity(0.08))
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
        HStack(spacing: 12) {
            actionButton("doc.on.clipboard", tip: "Copy") { store.copyItemToClipboard(item) }
            actionButton(item.isPinned ? "pin.slash" : "pin",
                         tip: item.isPinned ? "Unpin" : "Pin") { store.togglePin(item) }
            actionButton(item.isFavorite ? "heart.slash" : "heart",
                         tip: item.isFavorite ? "Unfav" : "Fav") { store.toggleFavorite(item) }
            Spacer()
            actionButton("trash", tip: "Delete") { store.deleteItem(item) }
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
        Divider()
        Button(item.isPinned ? "Unpin" : "Pin") { store.togglePin(item) }
        Button(item.isFavorite ? "Unfavorite" : "Favorite") { store.toggleFavorite(item) }
        Divider()
        if !store.shelves.isEmpty {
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

    // MARK: - Helpers

    private var categoryColor: Color {
        switch item.category {
        case .code:     return .green
        case .images:   return .purple
        case .links:    return .blue
        case .files:    return .orange
        case .notes:    return .yellow
        case .richText: return .indigo
        case .colors:   return .pink
        case .mixed:    return .gray
        case .archive:  return .brown
        }
    }

    private func timeAgo(_ date: Date) -> String {
        let s = Date().timeIntervalSince(date)
        if s < 60      { return "just now" }
        if s < 3600    { return "\(Int(s / 60))m ago" }
        if s < 86400   { return "\(Int(s / 3600))h ago" }
        if s < 604800  { return "\(Int(s / 86400))d ago" }
        let f = DateFormatter(); f.dateStyle = .short; return f.string(from: date)
    }

    private func parseHexColor(_ text: String) -> Color {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard t.hasPrefix("#") else { return .gray }
        let hex = String(t.dropFirst())
        guard hex.count == 6, let val = UInt64(hex, radix: 16) else { return .gray }
        return Color(
            red:   Double((val >> 16) & 0xFF) / 255,
            green: Double((val >> 8)  & 0xFF) / 255,
            blue:  Double( val        & 0xFF) / 255
        )
    }
}
