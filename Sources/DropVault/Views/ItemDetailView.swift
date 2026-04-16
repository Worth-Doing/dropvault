import SwiftUI
import AppKit

struct ItemDetailView: View {
    let item: VaultItem
    @EnvironmentObject var store: VaultStore
    @State private var editingTitle = ""
    @State private var isEditingTitle = false
    @State private var newTag = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerSection
                Divider()
                previewSection
                Divider()
                metadataSection
                tagsSection
                Divider()
                actionsSection
            }
            .padding(24)
        }
        .frame(minWidth: 280)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.3))
        .onChange(of: item.id) { _, _ in isEditingTitle = false }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack(spacing: 12) {
            Image(systemName: item.category.systemImage)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(item.category.color)
                .frame(width: 36, height: 36)
                .background(item.category.color.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 9))

            VStack(alignment: .leading, spacing: 3) {
                Text(item.category.displayName)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)

                if isEditingTitle {
                    TextField("Title", text: $editingTitle)
                        .textFieldStyle(.plain)
                        .font(.headline)
                        .onSubmit {
                            store.updateItemTitle(item, title: editingTitle)
                            isEditingTitle = false
                        }
                } else {
                    Text(item.title)
                        .font(.headline)
                        .lineLimit(3)
                        .onTapGesture(count: 2) {
                            editingTitle = item.title
                            isEditingTitle = true
                        }
                        .help("Double-click to edit title")
                }
            }
            Spacer()
        }
    }

    // MARK: - Preview

    @ViewBuilder
    private var previewSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("Preview")

            switch item.category {
            case .images:   imageDetail
            case .colors:   colorDetail
            case .code:     codeDetail
            case .links:    linkDetail
            default:        textDetail
            }
        }
    }

    @ViewBuilder
    private var imageDetail: some View {
        if let path = item.imageAssetPath,
           let data = PersistenceManager.shared.loadImageAsset(path: path),
           let nsImg = NSImage(data: data) {
            Image(nsImage: nsImg)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxHeight: 300)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
        }
    }

    @ViewBuilder
    private var colorDetail: some View {
        if let text = item.rawText {
            VStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(hex: text))
                    .frame(height: 80)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .strokeBorder(.white.opacity(0.2), lineWidth: 1)
                    )
                Text(text)
                    .font(.system(size: 16, design: .monospaced))
                    .textSelection(.enabled)
            }
        }
    }

    @ViewBuilder
    private var codeDetail: some View {
        if let text = item.rawText {
            ScrollView(.horizontal, showsIndicators: false) {
                Text(text)
                    .font(.system(size: 12, design: .monospaced))
                    .textSelection(.enabled)
                    .padding(12)
            }
            .frame(maxHeight: 300)
            .background(Color(nsColor: .textBackgroundColor).opacity(0.4))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    @ViewBuilder
    private var linkDetail: some View {
        if let url = item.linkURL {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "globe")
                        .foregroundStyle(.blue)
                    Text(url.absoluteString)
                        .font(.system(size: 13))
                        .foregroundStyle(.blue)
                        .textSelection(.enabled)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.blue.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 8))

                Button {
                    NSWorkspace.shared.open(url)
                } label: {
                    Label("Open in Browser", systemImage: "safari")
                        .font(.system(size: 12))
                }
                .buttonStyle(.link)
            }
        }
    }

    @ViewBuilder
    private var textDetail: some View {
        if let text = item.rawText {
            Text(text)
                .font(.system(size: 13))
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(Color(nsColor: .textBackgroundColor).opacity(0.25))
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    // MARK: - Metadata

    private var metadataSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("Details")
            metaRow("Created", DVDateFormatter.mediumString(item.createdAt))
            if item.updatedAt.timeIntervalSince(item.createdAt) > 1 {
                metaRow("Updated", DVDateFormatter.mediumString(item.updatedAt))
            }
            if let src = item.sourceApp { metaRow("Source", src) }
            if let sz = item.sizeBytes {
                metaRow("Size", ByteCountFormatter.string(fromByteCount: Int64(sz), countStyle: .file))
            }
            metaRow("Category", item.category.displayName)
            if let shelf = item.shelfID, let shelfObj = store.shelves.first(where: { $0.id == shelf }) {
                metaRow("Shelf", shelfObj.name)
            }
        }
    }

    // MARK: - Tags

    private var tagsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("Tags")

            FlowLayout(spacing: 6) {
                ForEach(item.tags, id: \.self) { tag in
                    HStack(spacing: 4) {
                        Text(tag)
                            .font(.system(size: 11, weight: .medium))
                        Button {
                            store.removeTag(item, tag: tag)
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.accentColor.opacity(0.12))
                    .clipShape(Capsule())
                }

                HStack(spacing: 4) {
                    TextField("Add tag", text: $newTag)
                        .textFieldStyle(.plain)
                        .font(.system(size: 11))
                        .frame(width: 80)
                        .onSubmit {
                            guard !newTag.isEmpty else { return }
                            store.addTag(item, tag: newTag)
                            newTag = ""
                        }
                    Image(systemName: "plus.circle")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(.quaternary)
                .clipShape(Capsule())
            }
        }
    }

    // MARK: - Actions

    private var actionsSection: some View {
        VStack(spacing: 10) {
            Button { store.copyItemToClipboard(item) } label: {
                Label("Copy to Clipboard", systemImage: "doc.on.clipboard")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            HStack(spacing: 10) {
                Button { store.togglePin(item) } label: {
                    Label(item.isPinned ? "Unpin" : "Pin",
                          systemImage: item.isPinned ? "pin.slash" : "pin")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)

                Button { store.toggleFavorite(item) } label: {
                    Label(item.isFavorite ? "Unfavorite" : "Favorite",
                          systemImage: item.isFavorite ? "heart.slash" : "heart")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }

            if let url = item.linkURL {
                Button {
                    NSWorkspace.shared.open(url)
                } label: {
                    Label("Open in Browser", systemImage: "safari")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }

            if let url = item.fileURL {
                Button {
                    NSWorkspace.shared.activateFileViewerSelecting([url])
                } label: {
                    Label("Reveal in Finder", systemImage: "folder")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }

            if !store.shelves.isEmpty {
                Menu {
                    ForEach(store.shelves) { shelf in
                        Button(shelf.name) { store.moveToShelf(item, shelfID: shelf.id) }
                    }
                    if item.shelfID != nil {
                        Divider()
                        Button("Remove from Shelf") { store.moveToShelf(item, shelfID: nil) }
                    }
                } label: {
                    Label("Move to Shelf", systemImage: "tray.and.arrow.down")
                        .frame(maxWidth: .infinity)
                }
            }

            Button(role: .destructive) { store.deleteItem(item) } label: {
                Label("Delete", systemImage: "trash")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
    }

    // MARK: - Helpers

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(.tertiary)
            .textCase(.uppercase)
    }

    private func metaRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .frame(width: 70, alignment: .leading)
            Text(value)
                .font(.system(size: 12))
            Spacer()
        }
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        computeLayout(proposal: proposal, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = computeLayout(proposal: proposal, subviews: subviews)
        for (i, pos) in result.positions.enumerated() {
            subviews[i].place(
                at: CGPoint(x: bounds.minX + pos.x, y: bounds.minY + pos.y),
                proposal: ProposedViewSize(subviews[i].sizeThatFits(.unspecified))
            )
        }
    }

    private func computeLayout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxW = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0, y: CGFloat = 0, rowH: CGFloat = 0, maxX: CGFloat = 0

        for sv in subviews {
            let sz = sv.sizeThatFits(.unspecified)
            if x + sz.width > maxW && x > 0 {
                x = 0; y += rowH + spacing; rowH = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowH = max(rowH, sz.height)
            x += sz.width + spacing
            maxX = max(maxX, x)
        }
        return (CGSize(width: maxX, height: y + rowH), positions)
    }
}
