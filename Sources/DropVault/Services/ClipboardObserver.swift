import Foundation
import AppKit
import Combine

final class ClipboardObserver: ObservableObject {
    private var timer: Timer?
    private var lastChangeCount: Int = 0
    private var onNewItem: ((VaultItem) -> Void)?

    @Published var isMonitoring: Bool = false

    func startMonitoring(onNewItem: @escaping (VaultItem) -> Void) {
        self.onNewItem = onNewItem
        self.lastChangeCount = NSPasteboard.general.changeCount
        self.isMonitoring = true

        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.checkClipboard()
        }
    }

    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
        isMonitoring = false
    }

    // MARK: - Polling

    private func checkClipboard() {
        let pasteboard = NSPasteboard.general
        let currentCount = pasteboard.changeCount
        guard currentCount != lastChangeCount else { return }
        lastChangeCount = currentCount

        let sourceApp = NSWorkspace.shared.frontmostApplication?.localizedName

        if let item = extractContent(from: pasteboard, sourceApp: sourceApp) {
            DispatchQueue.main.async { [weak self] in
                self?.onNewItem?(item)
            }
        }
    }

    // MARK: - Content Extraction

    private func extractContent(from pasteboard: NSPasteboard, sourceApp: String?) -> VaultItem? {
        // File URLs
        if let urls = pasteboard.readObjects(forClasses: [NSURL.self],
                                              options: [.urlReadingFileURLsOnly: true]) as? [URL],
           let url = urls.first {
            return makeFileItem(url: url, sourceApp: sourceApp)
        }

        // Images
        if let data = pasteboard.data(forType: .tiff) ?? pasteboard.data(forType: .png) {
            return makeImageItem(data: data, sourceApp: sourceApp)
        }

        // Text (plain strings, URLs, code, etc.)
        if let text = pasteboard.string(forType: .string),
           !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return makeTextItem(text: text, sourceApp: sourceApp)
        }

        return nil
    }

    // MARK: - Item Builders

    private func makeTextItem(text: String, sourceApp: String?) -> VaultItem {
        let category = ClassificationEngine.classify(text: text)
        let title    = ClassificationEngine.generateTitle(for: text, category: category)
        let linkURL  = ClassificationEngine.extractLinkURL(from: text)
        let preview  = text.count > 300 ? String(text.prefix(300)) + "..." : text

        return VaultItem(
            category: category,
            sourceApp: sourceApp,
            title: title,
            previewText: preview,
            rawText: text,
            linkURL: linkURL,
            contentHash: stableHash(text),
            sizeBytes: text.utf8.count
        )
    }

    private func makeImageItem(data: Data, sourceApp: String?) -> VaultItem {
        let imageID = UUID()
        let path = PersistenceManager.shared.saveImageAsset(data: data, id: imageID)

        return VaultItem(
            id: imageID,
            category: .images,
            sourceApp: sourceApp,
            title: "Image — \(shortDate(Date()))",
            previewText: "\(data.count / 1024) KB image",
            imageAssetPath: path,
            contentHash: stableHash(data),
            sizeBytes: data.count
        )
    }

    private func makeFileItem(url: URL, sourceApp: String?) -> VaultItem {
        let ext = url.pathExtension.lowercased()
        let imageExts: Set<String> = ["png","jpg","jpeg","gif","webp","tiff","bmp","svg","heic"]
        let category: VaultCategory = imageExts.contains(ext) ? .images : .files
        let size = (try? FileManager.default.attributesOfItem(atPath: url.path)[.size] as? Int) ?? 0

        return VaultItem(
            category: category,
            sourceApp: sourceApp,
            title: url.lastPathComponent,
            previewText: ext.uppercased() + " file",
            fileURL: url,
            contentHash: stableHash(url.absoluteString),
            sizeBytes: size
        )
    }

    // MARK: - Helpers

    private func stableHash(_ string: String) -> String {
        stableHash(Data(string.utf8))
    }

    private func stableHash(_ data: Data) -> String {
        // FNV-1a 64-bit for deterministic, fast hashing
        var hash: UInt64 = 14695981039346656037
        for byte in data {
            hash ^= UInt64(byte)
            hash &*= 1099511628211
        }
        return String(hash, radix: 16)
    }

    private func shortDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateStyle = .short
        f.timeStyle = .short
        return f.string(from: date)
    }
}
