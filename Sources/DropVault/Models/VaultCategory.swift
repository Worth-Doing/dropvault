import Foundation

enum VaultCategory: String, Codable, CaseIterable, Identifiable {
    case code
    case images
    case links
    case files
    case notes
    case richText
    case colors
    case mixed
    case archive

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .code: return "Code"
        case .images: return "Images"
        case .links: return "Links"
        case .files: return "Files"
        case .notes: return "Notes"
        case .richText: return "Rich Text"
        case .colors: return "Colors"
        case .mixed: return "Mixed"
        case .archive: return "Archive"
        }
    }

    var systemImage: String {
        switch self {
        case .code: return "chevron.left.forwardslash.chevron.right"
        case .images: return "photo"
        case .links: return "link"
        case .files: return "doc"
        case .notes: return "note.text"
        case .richText: return "text.justify"
        case .colors: return "paintpalette"
        case .mixed: return "square.stack.3d.up"
        case .archive: return "archivebox"
        }
    }
}
