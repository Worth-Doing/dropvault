import Foundation
import SwiftUI
import AppKit
import Combine

// MARK: - Sidebar Filter

enum SidebarFilter: Hashable {
    case all
    case category(VaultCategory)
    case pinned
    case favorites
    case recent
    case shelf(UUID)
    case trash
}

// MARK: - Vault Store

final class VaultStore: ObservableObject {
    @Published var items: [VaultItem] = []
    @Published var shelves: [Shelf] = []
    @Published var searchText: String = ""
    @Published var selectedFilter: SidebarFilter = .all
    @Published var selectedItemID: UUID? = nil

    private let clipboardObserver = ClipboardObserver()
    private let persistence = PersistenceManager.shared
    private var recentHashes: [String: Date] = [:]

    init() {
        items = persistence.loadItems()
        shelves = persistence.loadShelves()
        startClipboardMonitoring()
    }

    // MARK: - Clipboard

    func startClipboardMonitoring() {
        clipboardObserver.startMonitoring { [weak self] newItem in
            self?.addItem(newItem)
        }
    }

    // MARK: - Item CRUD

    func addItem(_ item: VaultItem) {
        // Dedup: same hash within 2 seconds
        if let lastTime = recentHashes[item.contentHash],
           Date().timeIntervalSince(lastTime) < 2.0 {
            return
        }
        recentHashes[item.contentHash] = Date()

        // Skip if most recent item has identical content
        if let last = items.first, last.contentHash == item.contentHash { return }

        items.insert(item, at: 0)

        // Cap at 5 000 items
        while items.count > 5000 {
            let removed = items.removeLast()
            if let path = removed.imageAssetPath { persistence.deleteImageAsset(path: path) }
        }

        persistence.saveItems(items)
    }

    func deleteItem(_ item: VaultItem) {
        items.removeAll { $0.id == item.id }
        if let path = item.imageAssetPath { persistence.deleteImageAsset(path: path) }
        if selectedItemID == item.id { selectedItemID = nil }
        persistence.saveItems(items)
    }

    func togglePin(_ item: VaultItem) {
        guard let idx = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[idx].isPinned.toggle()
        items[idx].updatedAt = Date()
        persistence.saveItems(items)
    }

    func toggleFavorite(_ item: VaultItem) {
        guard let idx = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[idx].isFavorite.toggle()
        items[idx].updatedAt = Date()
        persistence.saveItems(items)
    }

    func updateItemTitle(_ item: VaultItem, title: String) {
        guard let idx = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[idx].title = title
        items[idx].updatedAt = Date()
        persistence.saveItems(items)
    }

    func addTag(_ item: VaultItem, tag: String) {
        guard let idx = items.firstIndex(where: { $0.id == item.id }) else { return }
        guard !items[idx].tags.contains(tag) else { return }
        items[idx].tags.append(tag)
        items[idx].updatedAt = Date()
        persistence.saveItems(items)
    }

    func moveToShelf(_ item: VaultItem, shelfID: UUID?) {
        guard let idx = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[idx].shelfID = shelfID
        items[idx].updatedAt = Date()
        persistence.saveItems(items)
    }

    func copyItemToClipboard(_ item: VaultItem) {
        let pb = NSPasteboard.general
        pb.clearContents()
        if let text = item.rawText {
            pb.setString(text, forType: .string)
        } else if let path = item.imageAssetPath,
                  let data = persistence.loadImageAsset(path: path) {
            pb.setData(data, forType: .tiff)
        } else if let url = item.fileURL {
            pb.writeObjects([url as NSURL])
        }
    }

    // MARK: - Shelves

    func createShelf(name: String, icon: String = "tray") {
        shelves.append(Shelf(name: name, icon: icon))
        persistence.saveShelves(shelves)
    }

    func deleteShelf(_ shelf: Shelf) {
        for i in items.indices where items[i].shelfID == shelf.id {
            items[i].shelfID = nil
        }
        shelves.removeAll { $0.id == shelf.id }
        persistence.saveShelves(shelves)
        persistence.saveItems(items)
    }

    // MARK: - Drop Handling

    func handleDrop(providers: [NSItemProvider]) -> Bool {
        var handled = false
        for provider in providers {
            if provider.canLoadObject(ofClass: NSURL.self) {
                _ = provider.loadObject(ofClass: NSURL.self) { [weak self] reading, _ in
                    guard let url = reading as? URL else { return }
                    DispatchQueue.main.async {
                        if url.isFileURL {
                            self?.addItem(self!.makeFileDropItem(url: url))
                        } else {
                            self?.addItem(VaultItem(
                                category: .links,
                                title: url.host ?? url.absoluteString,
                                previewText: url.absoluteString,
                                rawText: url.absoluteString,
                                linkURL: url,
                                contentHash: url.absoluteString
                            ))
                        }
                    }
                }
                handled = true
            } else if provider.canLoadObject(ofClass: NSImage.self) {
                _ = provider.loadObject(ofClass: NSImage.self) { [weak self] reading, _ in
                    guard let image = reading as? NSImage,
                          let tiffData = image.tiffRepresentation else { return }
                    DispatchQueue.main.async {
                        let imgID = UUID()
                        let path = PersistenceManager.shared.saveImageAsset(data: tiffData, id: imgID)
                        self?.addItem(VaultItem(
                            id: imgID,
                            category: .images,
                            title: "Dropped Image",
                            previewText: "\(tiffData.count / 1024) KB",
                            imageAssetPath: path,
                            contentHash: "\(tiffData.hashValue)",
                            sizeBytes: tiffData.count
                        ))
                    }
                }
                handled = true
            } else if provider.canLoadObject(ofClass: NSString.self) {
                _ = provider.loadObject(ofClass: NSString.self) { [weak self] reading, _ in
                    guard let text = reading as? String else { return }
                    DispatchQueue.main.async {
                        let cat   = ClassificationEngine.classify(text: text)
                        let title = ClassificationEngine.generateTitle(for: text, category: cat)
                        self?.addItem(VaultItem(
                            category: cat,
                            title: title,
                            previewText: String(text.prefix(300)),
                            rawText: text,
                            linkURL: ClassificationEngine.extractLinkURL(from: text),
                            contentHash: text
                        ))
                    }
                }
                handled = true
            }
        }
        return handled
    }

    private func makeFileDropItem(url: URL) -> VaultItem {
        let ext = url.pathExtension.lowercased()
        let imageExts: Set<String> = ["png","jpg","jpeg","gif","webp","tiff","bmp","svg","heic"]
        let category: VaultCategory = imageExts.contains(ext) ? .images : .files
        let size = (try? FileManager.default.attributesOfItem(atPath: url.path)[.size] as? Int) ?? 0

        return VaultItem(
            category: category,
            title: url.lastPathComponent,
            previewText: "\(ext.uppercased()) — \(ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file))",
            fileURL: url,
            contentHash: url.absoluteString,
            sizeBytes: size
        )
    }

    // MARK: - Filtering

    var filteredItems: [VaultItem] {
        var result = items

        switch selectedFilter {
        case .all:        break
        case .category(let c): result = result.filter { $0.category == c }
        case .pinned:     result = result.filter { $0.isPinned }
        case .favorites:  result = result.filter { $0.isFavorite }
        case .recent:
            let cutoff = Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date()
            result = result.filter { $0.createdAt > cutoff }
        case .shelf(let id): result = result.filter { $0.shelfID == id }
        case .trash:      result = []
        }

        if !searchText.isEmpty {
            let q = searchText.lowercased()
            result = result.filter { item in
                item.title.lowercased().contains(q) ||
                (item.rawText?.lowercased().contains(q) ?? false) ||
                (item.previewText?.lowercased().contains(q) ?? false) ||
                (item.sourceApp?.lowercased().contains(q) ?? false) ||
                (item.linkURL?.absoluteString.lowercased().contains(q) ?? false) ||
                item.tags.contains { $0.lowercased().contains(q) }
            }
        }

        return result
    }

    var selectedItem: VaultItem? {
        guard let id = selectedItemID else { return nil }
        return items.first { $0.id == id }
    }

    // MARK: - Stats

    var itemCountByCategory: [VaultCategory: Int] {
        Dictionary(grouping: items, by: \.category).mapValues(\.count)
    }
    var totalItemCount: Int { items.count }
    var pinnedCount: Int { items.filter(\.isPinned).count }
    var favoritesCount: Int { items.filter(\.isFavorite).count }

    // MARK: - Bulk Actions

    func clearNonPinned() {
        let removed = items.filter { !$0.isPinned }
        for r in removed {
            if let path = r.imageAssetPath { persistence.deleteImageAsset(path: path) }
        }
        items.removeAll { !$0.isPinned }
        selectedItemID = nil
        persistence.saveItems(items)
    }
}
