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
    @Published var sortOrder: SortOrder = .dateNewest
    @Published var viewMode: ViewMode = .grid
    @Published var isMonitoring: Bool = true
    @Published var showCopyConfirmation: Bool = false

    private let clipboardObserver = ClipboardObserver()
    private let persistence = PersistenceManager.shared
    private var recentHashes: [String: Date] = [:]
    var dropZoneController: FloatingDropZoneController?

    private var maxHistoryItems: Int {
        let stored = UserDefaults.standard.integer(forKey: "maxHistoryItems")
        return stored > 0 ? stored : 5000
    }

    init() {
        items = persistence.loadItems()
        shelves = persistence.loadShelves()
        startClipboardMonitoring()
    }

    // MARK: - Drop Zone

    func setupDropZone() {
        guard dropZoneController == nil else { return }
        dropZoneController = FloatingDropZoneController(store: self)
        if UserDefaults.standard.object(forKey: "showDropZoneOnLaunch") == nil || UserDefaults.standard.bool(forKey: "showDropZoneOnLaunch") {
            dropZoneController?.show()
        }
    }

    func toggleDropZone() {
        dropZoneController?.toggle()
    }

    // MARK: - Clipboard Monitoring

    func startClipboardMonitoring() {
        isMonitoring = true
        clipboardObserver.startMonitoring { [weak self] newItem in
            self?.addItem(newItem)
        }
    }

    func stopClipboardMonitoring() {
        isMonitoring = false
        clipboardObserver.stopMonitoring()
    }

    func toggleMonitoring() {
        if isMonitoring { stopClipboardMonitoring() } else { startClipboardMonitoring() }
    }

    // MARK: - Item CRUD

    func addItem(_ item: VaultItem) {
        if let lastTime = recentHashes[item.contentHash],
           Date().timeIntervalSince(lastTime) < 2.0 {
            return
        }
        recentHashes[item.contentHash] = Date()

        if let last = items.first, last.contentHash == item.contentHash { return }

        items.insert(item, at: 0)

        let cap = maxHistoryItems
        while items.count > cap {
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
        let cleaned = tag.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty, !items[idx].tags.contains(cleaned) else { return }
        items[idx].tags.append(cleaned)
        items[idx].updatedAt = Date()
        persistence.saveItems(items)
    }

    func removeTag(_ item: VaultItem, tag: String) {
        guard let idx = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[idx].tags.removeAll { $0 == tag }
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

        withAnimation(.easeInOut(duration: 0.2)) { showCopyConfirmation = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeInOut(duration: 0.3)) { self.showCopyConfirmation = false }
        }
    }

    // MARK: - Shelves

    func createShelf(name: String, icon: String = "tray") {
        shelves.append(Shelf(name: name, icon: icon))
        persistence.saveShelves(shelves)
    }

    func renameShelf(_ shelf: Shelf, name: String) {
        guard let idx = shelves.firstIndex(where: { $0.id == shelf.id }) else { return }
        shelves[idx].name = name
        persistence.saveShelves(shelves)
    }

    func updateShelfIcon(_ shelf: Shelf, icon: String) {
        guard let idx = shelves.firstIndex(where: { $0.id == shelf.id }) else { return }
        shelves[idx].icon = icon
        persistence.saveShelves(shelves)
    }

    func deleteShelf(_ shelf: Shelf) {
        for i in items.indices where items[i].shelfID == shelf.id {
            items[i].shelfID = nil
        }
        shelves.removeAll { $0.id == shelf.id }
        if case .shelf(let id) = selectedFilter, id == shelf.id {
            selectedFilter = .all
        }
        persistence.saveShelves(shelves)
        persistence.saveItems(items)
    }

    // MARK: - Drop Handling

    func handleDrop(providers: [NSItemProvider]) -> Bool {
        var handled = false
        for provider in providers {
            if provider.canLoadObject(ofClass: NSURL.self) {
                _ = provider.loadObject(ofClass: NSURL.self) { [weak self] reading, _ in
                    guard let self, let url = reading as? URL else { return }
                    DispatchQueue.main.async {
                        if url.isFileURL {
                            self.addItem(self.makeFileDropItem(url: url))
                        } else {
                            self.addItem(VaultItem(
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
                    guard let self,
                          let image = reading as? NSImage,
                          let tiffData = image.tiffRepresentation else { return }
                    DispatchQueue.main.async {
                        let imgID = UUID()
                        let path = PersistenceManager.shared.saveImageAsset(data: tiffData, id: imgID)
                        self.addItem(VaultItem(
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
                    guard let self, let text = reading as? String else { return }
                    DispatchQueue.main.async {
                        let cat   = ClassificationEngine.classify(text: text)
                        let title = ClassificationEngine.generateTitle(for: text, category: cat)
                        self.addItem(VaultItem(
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
            previewText: "\(ext.uppercased()) \u{2014} \(ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file))",
            fileURL: url,
            contentHash: url.absoluteString,
            sizeBytes: size
        )
    }

    // MARK: - Filtering & Sorting

    var filteredItems: [VaultItem] {
        var result = items

        switch selectedFilter {
        case .all:             break
        case .category(let c): result = result.filter { $0.category == c }
        case .pinned:          result = result.filter { $0.isPinned }
        case .favorites:       result = result.filter { $0.isFavorite }
        case .recent:
            let cutoff = Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date()
            result = result.filter { $0.createdAt > cutoff }
        case .shelf(let id):   result = result.filter { $0.shelfID == id }
        case .trash:           result = []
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

        switch sortOrder {
        case .dateNewest: break  // already newest-first from insert order
        case .dateOldest: result.reverse()
        case .titleAZ:    result.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        case .titleZA:    result.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedDescending }
        case .sizeDesc:   result.sort { ($0.sizeBytes ?? 0) > ($1.sizeBytes ?? 0) }
        case .category:   result.sort { $0.category.rawValue < $1.category.rawValue }
        }

        return result
    }

    var selectedItem: VaultItem? {
        guard let id = selectedItemID else { return nil }
        return items.first { $0.id == id }
    }

    // MARK: - Navigation

    func selectNextItem() {
        let filtered = filteredItems
        guard !filtered.isEmpty else { return }
        if let current = selectedItemID, let idx = filtered.firstIndex(where: { $0.id == current }) {
            let next = filtered.index(after: idx)
            selectedItemID = next < filtered.endIndex ? filtered[next].id : filtered.first?.id
        } else {
            selectedItemID = filtered.first?.id
        }
    }

    func selectPreviousItem() {
        let filtered = filteredItems
        guard !filtered.isEmpty else { return }
        if let current = selectedItemID, let idx = filtered.firstIndex(where: { $0.id == current }) {
            if idx > filtered.startIndex {
                selectedItemID = filtered[filtered.index(before: idx)].id
            } else {
                selectedItemID = filtered.last?.id
            }
        } else {
            selectedItemID = filtered.last?.id
        }
    }

    // MARK: - Stats

    var itemCountByCategory: [VaultCategory: Int] {
        Dictionary(grouping: items, by: \.category).mapValues(\.count)
    }
    var totalItemCount: Int { items.count }
    var pinnedCount: Int { items.filter(\.isPinned).count }
    var favoritesCount: Int { items.filter(\.isFavorite).count }

    func shelfItemCount(_ shelfID: UUID) -> Int {
        items.filter { $0.shelfID == shelfID }.count
    }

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

    // MARK: - Export

    func exportData() {
        _ = persistence.exportItems(items, shelves: shelves)
    }

    func importData() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false

        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard let payload = persistence.importItems(from: url) else { return }

        // Merge imported items (skip duplicates by content hash)
        let existingHashes = Set(items.map(\.contentHash))
        let newItems = payload.items.filter { !existingHashes.contains($0.contentHash) }
        items.insert(contentsOf: newItems, at: 0)

        // Merge shelves (skip duplicates by name)
        let existingNames = Set(shelves.map(\.name))
        let newShelves = payload.shelves.filter { !existingNames.contains($0.name) }
        shelves.append(contentsOf: newShelves)

        persistence.saveItems(items)
        persistence.saveShelves(shelves)
    }
}
