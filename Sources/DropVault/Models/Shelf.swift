import Foundation

struct Shelf: Identifiable, Codable {
    let id: UUID
    var name: String
    var createdAt: Date
    var icon: String

    init(id: UUID = UUID(), name: String, createdAt: Date = Date(), icon: String = "tray") {
        self.id = id
        self.name = name
        self.createdAt = createdAt
        self.icon = icon
    }
}
