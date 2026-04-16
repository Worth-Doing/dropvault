import Foundation

struct VaultItem: Identifiable, Codable, Hashable {
    let id: UUID
    var createdAt: Date
    var updatedAt: Date
    var category: VaultCategory
    var sourceApp: String?
    var title: String
    var previewText: String?
    var rawText: String?
    var fileURL: URL?
    var imageAssetPath: String?
    var linkURL: URL?
    var isPinned: Bool
    var isFavorite: Bool
    var tags: [String]
    var shelfID: UUID?
    var contentHash: String
    var sizeBytes: Int?

    init(
        id: UUID = UUID(),
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        category: VaultCategory,
        sourceApp: String? = nil,
        title: String,
        previewText: String? = nil,
        rawText: String? = nil,
        fileURL: URL? = nil,
        imageAssetPath: String? = nil,
        linkURL: URL? = nil,
        isPinned: Bool = false,
        isFavorite: Bool = false,
        tags: [String] = [],
        shelfID: UUID? = nil,
        contentHash: String = "",
        sizeBytes: Int? = nil
    ) {
        self.id = id
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.category = category
        self.sourceApp = sourceApp
        self.title = title
        self.previewText = previewText
        self.rawText = rawText
        self.fileURL = fileURL
        self.imageAssetPath = imageAssetPath
        self.linkURL = linkURL
        self.isPinned = isPinned
        self.isFavorite = isFavorite
        self.tags = tags
        self.shelfID = shelfID
        self.contentHash = contentHash
        self.sizeBytes = sizeBytes
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: VaultItem, rhs: VaultItem) -> Bool {
        lhs.id == rhs.id
    }
}
