import Foundation

struct ClassificationEngine {

    // MARK: - Public API

    static func classify(text: String) -> VaultCategory {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if isColorValue(trimmed) { return .colors }
        if isURL(trimmed)        { return .links }
        if isCode(trimmed)       { return .code }
        return .notes
    }

    static func generateTitle(for text: String, category: VaultCategory) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        switch category {
        case .links:
            if let url = URL(string: trimmed) {
                return url.host ?? String(trimmed.prefix(60))
            }
            return String(trimmed.prefix(60))
        case .colors:
            return "Color: \(trimmed)"
        default:
            let firstLine = trimmed.components(separatedBy: .newlines).first ?? trimmed
            return String(firstLine.prefix(80))
        }
    }

    static func extractLinkURL(from text: String) -> URL? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let urlPattern = #"https?://[^\s]+"#
        if let range = trimmed.range(of: urlPattern, options: .regularExpression) {
            return URL(string: String(trimmed[range]))
        }
        if trimmed.hasPrefix("www.") {
            return URL(string: "https://\(trimmed)")
        }
        return nil
    }

    // MARK: - Detection Rules

    static func isURL(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.components(separatedBy: .newlines).count <= 2 else { return false }
        if trimmed.range(of: #"^https?://[^\s]+"#, options: .regularExpression) != nil { return true }
        if trimmed.range(of: #"^www\.[^\s]+"#, options: .regularExpression) != nil { return true }
        return false
    }

    static func isCode(_ text: String) -> Bool {
        let codeKeywords: [String] = [
            "func ", "var ", "let ", "import ", "class ", "struct ", "enum ",
            "def ", "return ", "if __name__",
            "function ", "const ", "=>", "require(",
            "public ", "private ", "protected ", "static ",
            "#include", "#import", "#define",
            "package ", "interface ",
            "fn ", "pub ", "mod ", "use ",
            "SELECT ", "INSERT ", "UPDATE ", "DELETE ", "FROM ",
        ]

        let syntaxPatterns: [String] = [
            #"\{[\s\S]*\}"#,
            #";\s*$"#,
            #"^\s{2,}\S"#,
            #"->\s*\w+"#,
            #"\w+\(.*\)\s*\{"#,
            #"//\s*\w+"#,
            #"/\*[\s\S]*?\*/"#,
        ]

        var keywordHits = 0
        let lowerText = text.lowercased()
        for kw in codeKeywords {
            if text.contains(kw) || lowerText.contains(kw.lowercased()) {
                keywordHits += 1
            }
        }
        if keywordHits >= 2 { return true }

        var patternHits = 0
        for pattern in syntaxPatterns {
            if text.range(of: pattern, options: .regularExpression) != nil {
                patternHits += 1
            }
        }
        if patternHits >= 2 { return true }

        if text.contains("```") { return true }

        return false
    }

    static func isColorValue(_ text: String) -> Bool {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.range(of: #"^#([0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$"#, options: .regularExpression) != nil { return true }
        if t.range(of: #"^rgba?\(\s*\d+"#, options: .regularExpression) != nil { return true }
        if t.range(of: #"^hsla?\(\s*\d+"#, options: .regularExpression) != nil { return true }
        return false
    }
}
