import SwiftUI

// MARK: - Category Colors

extension VaultCategory {
    var color: Color {
        switch self {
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
}

// MARK: - Color Parsing

extension Color {
    init(hex: String) {
        let t = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        let hexStr = t.hasPrefix("#") ? String(t.dropFirst()) : t
        guard (hexStr.count == 6 || hexStr.count == 8),
              let val = UInt64(hexStr, radix: 16) else {
            self = .gray
            return
        }
        if hexStr.count == 8 {
            self.init(
                red:   Double((val >> 24) & 0xFF) / 255,
                green: Double((val >> 16) & 0xFF) / 255,
                blue:  Double((val >> 8) & 0xFF) / 255,
                opacity: Double(val & 0xFF) / 255
            )
        } else {
            self.init(
                red:   Double((val >> 16) & 0xFF) / 255,
                green: Double((val >> 8)  & 0xFF) / 255,
                blue:  Double( val        & 0xFF) / 255
            )
        }
    }
}

// MARK: - Date Formatting

enum DVDateFormatter {
    private static let medium: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    private static let short: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .short
        return f
    }()

    static func mediumString(_ date: Date) -> String {
        medium.string(from: date)
    }

    static func timeAgo(_ date: Date) -> String {
        let s = Date().timeIntervalSince(date)
        if s < 60      { return "just now" }
        if s < 3600    { return "\(Int(s / 60))m ago" }
        if s < 86400   { return "\(Int(s / 3600))h ago" }
        if s < 604800  { return "\(Int(s / 86400))d ago" }
        return short.string(from: date)
    }
}

// MARK: - Sort Order

enum SortOrder: String, CaseIterable, Identifiable {
    case dateNewest = "Newest First"
    case dateOldest = "Oldest First"
    case titleAZ    = "Title A\u{2013}Z"
    case titleZA    = "Title Z\u{2013}A"
    case sizeDesc   = "Largest First"
    case category   = "By Category"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .dateNewest: return "arrow.down"
        case .dateOldest: return "arrow.up"
        case .titleAZ:    return "textformat.abc"
        case .titleZA:    return "textformat.abc"
        case .sizeDesc:   return "externaldrive"
        case .category:   return "square.grid.2x2"
        }
    }
}

// MARK: - View Mode

enum ViewMode: String, CaseIterable, Identifiable {
    case grid
    case list

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .grid: return "square.grid.2x2"
        case .list: return "list.bullet"
        }
    }

    var label: String {
        switch self {
        case .grid: return "Grid"
        case .list: return "List"
        }
    }
}
