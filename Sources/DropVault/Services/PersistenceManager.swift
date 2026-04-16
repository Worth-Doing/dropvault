import Foundation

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
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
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
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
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
}
