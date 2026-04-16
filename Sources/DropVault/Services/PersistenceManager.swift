import Foundation
import AppKit

final class PersistenceManager {
    static let shared = PersistenceManager()

    private let fileManager = FileManager.default
    private let appSupportDir: URL
    private let itemsFile: URL
    private let shelvesFile: URL
    private let assetsDir: URL

    private init() {
        let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        appSupportDir = base.appendingPathComponent("DropVault", isDirectory: true)
        itemsFile     = appSupportDir.appendingPathComponent("items.json")
        shelvesFile   = appSupportDir.appendingPathComponent("shelves.json")
        assetsDir     = appSupportDir.appendingPathComponent("assets", isDirectory: true)

        try? fileManager.createDirectory(at: appSupportDir, withIntermediateDirectories: true)
        try? fileManager.createDirectory(at: assetsDir, withIntermediateDirectories: true)
    }

    // MARK: - Items

    func loadItems() -> [VaultItem] {
        guard let data = try? Data(contentsOf: itemsFile) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode([VaultItem].self, from: data)) ?? []
    }

    func saveItems(_ items: [VaultItem]) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .sortedKeys
        guard let data = try? encoder.encode(items) else { return }
        try? data.write(to: itemsFile, options: .atomic)
    }

    // MARK: - Shelves

    func loadShelves() -> [Shelf] {
        guard let data = try? Data(contentsOf: shelvesFile) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode([Shelf].self, from: data)) ?? []
    }

    func saveShelves(_ shelves: [Shelf]) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .sortedKeys
        guard let data = try? encoder.encode(shelves) else { return }
        try? data.write(to: shelvesFile, options: .atomic)
    }

    // MARK: - Image Assets

    func saveImageAsset(data: Data, id: UUID) -> String {
        let fileName = "\(id.uuidString).png"
        let fileURL = assetsDir.appendingPathComponent(fileName)
        try? data.write(to: fileURL, options: .atomic)
        return fileName
    }

    func loadImageAsset(path: String) -> Data? {
        let fileURL = assetsDir.appendingPathComponent(path)
        return try? Data(contentsOf: fileURL)
    }

    func deleteImageAsset(path: String) {
        let fileURL = assetsDir.appendingPathComponent(path)
        try? fileManager.removeItem(at: fileURL)
    }

    var assetsDirectory: URL { assetsDir }

    // MARK: - Export / Import

    func exportItems(_ items: [VaultItem], shelves: [Shelf]) -> URL? {
        let payload = ExportPayload(items: items, shelves: shelves, exportedAt: Date())
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(payload) else { return nil }

        let panel = NSSavePanel()
        panel.nameFieldStringValue = "DropVault-Export.json"
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true

        guard panel.runModal() == .OK, let url = panel.url else { return nil }
        try? data.write(to: url, options: .atomic)
        return url
    }

    func importItems(from url: URL) -> ExportPayload? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(ExportPayload.self, from: data)
    }

    // MARK: - Storage Info

    var storageSizeBytes: Int64 {
        let items = (try? fileManager.attributesOfItem(atPath: itemsFile.path)[.size] as? Int64) ?? 0
        let shelves = (try? fileManager.attributesOfItem(atPath: shelvesFile.path)[.size] as? Int64) ?? 0
        let assetsSize = directorySize(assetsDir)
        return items + shelves + assetsSize
    }

    private func directorySize(_ url: URL) -> Int64 {
        guard let enumerator = fileManager.enumerator(at: url, includingPropertiesForKeys: [.fileSizeKey]) else { return 0 }
        var total: Int64 = 0
        for case let fileURL as URL in enumerator {
            let size = (try? fileURL.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            total += Int64(size)
        }
        return total
    }
}

// MARK: - Export Payload

struct ExportPayload: Codable {
    let items: [VaultItem]
    let shelves: [Shelf]
    let exportedAt: Date
}
