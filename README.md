<p align="center">
  <img src="Resources/AppIcon.svg" width="180" height="180" alt="DropVault Icon"/>
</p>

<h1 align="center">DropVault</h1>

<p align="center">
  <strong>Capture Everything. Lose Nothing.</strong><br/>
  The Visual Memory Layer for macOS.
</p>

<p align="center">
  <a href="https://github.com/Worth-Doing/dropvault/releases/latest"><img src="https://img.shields.io/github/v/release/Worth-Doing/dropvault?style=flat-square&color=e94560&label=Download" alt="Download"/></a>
  <img src="https://img.shields.io/badge/platform-macOS%2014%2B-0f3460?style=flat-square&logo=apple&logoColor=white" alt="macOS 14+"/>
  <img src="https://img.shields.io/badge/swift-5.9-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 5.9"/>
  <img src="https://img.shields.io/badge/UI-SwiftUI-007AFF?style=flat-square&logo=swift&logoColor=white" alt="SwiftUI"/>
  <img src="https://img.shields.io/badge/build-SPM-lightgrey?style=flat-square" alt="Swift Package Manager"/>
  <img src="https://img.shields.io/badge/notarized-Apple-000000?style=flat-square&logo=apple&logoColor=white" alt="Apple Notarized"/>
  <img src="https://img.shields.io/badge/license-MIT-green?style=flat-square" alt="MIT License"/>
  <img src="https://img.shields.io/github/repo-size/Worth-Doing/dropvault?style=flat-square&color=533483" alt="Repo Size"/>
  <img src="https://img.shields.io/badge/no%20Xcode-required-yellow?style=flat-square" alt="No Xcode Required"/>
  <img src="https://img.shields.io/badge/local--first-privacy-16213e?style=flat-square&logo=shieldsdotio&logoColor=white" alt="Local-First"/>
</p>

---

<p align="center">
  <a href="https://github.com/Worth-Doing/dropvault/releases/latest/download/DropVault-1.0.0.dmg">
    <img src="https://img.shields.io/badge/%E2%AC%87%EF%B8%8F%20Download-DropVault--1.0.0.dmg-e94560?style=for-the-badge&logo=apple&logoColor=white" alt="Download DMG"/>
  </a>
</p>

---

## What is DropVault?

DropVault is a **next-generation macOS clipboard and drag-and-drop command center** built entirely in **Swift + SwiftUI** — without Xcode.

It transforms the primitive system clipboard into a **persistent, visual, organized workflow system**.

**DropVault is not just a clipboard manager.**
It is a **visual memory layer for the desktop** that:

- Remembers everything you copy
- Accepts anything you drag into it
- Organizes content automatically
- Turns temporary fragments into reusable assets

Think of it as a mix between:

| Concept | What it does |
|---|---|
| Premium Clipboard Manager | Persistent visual history of everything you copy |
| Lightweight Local Asset Vault | Store and retrieve text, code, images, files, colors |
| Drag-and-Drop Inbox | Floating drop zone that catches anything you drag |
| Visual Staging Area | Cards, previews, shelves for active work |

> *"The clipboard macOS should have had if it were redesigned from scratch for 2026."*

---

## Screenshots

### Main Window — Three-Column Layout

```
┌─────────────┬──────────────────────────────┬────────────────────┐
│  SIDEBAR    │      HISTORY GRID            │    INSPECTOR       │
│             │                              │                    │
│  Library    │  ┌────────┐  ┌────────┐      │  Category: Code    │
│  ○ All      │  │ Card 1 │  │ Card 2 │      │  Title: main.swift │
│  ○ Recent   │  │ Code   │  │ Link   │      │                    │
│  ○ Pinned   │  └────────┘  └────────┘      │  ┌──────────────┐  │
│  ○ Favs     │  ┌────────┐  ┌────────┐      │  │ Preview      │  │
│             │  │ Card 3 │  │ Card 4 │      │  │              │  │
│  Categories │  │ Image  │  │ Note   │      │  └──────────────┘  │
│  ○ Code     │  └────────┘  └────────┘      │                    │
│  ○ Images   │                              │  Source: VS Code   │
│  ○ Links    │                              │  Size: 2.4 KB      │
│  ○ Files    │  Search: [_______________]   │                    │
│  ○ Notes    │                              │  [Copy] [Pin] [Fav]│
│  ○ Colors   │                              │  [Delete]          │
│             │                              │                    │
│  Shelves    │                              │                    │
│  + New      │                              │                    │
└─────────────┴──────────────────────────────┴────────────────────┘
```

### Floating Drop Zone

```
               ┌─────────────────┐
               │    ╲    ╱       │
               │     ╲  ╱        │
               │      ╲╱         │
               │                 │
               │   DropVault     │
               └─────────────────┘
          Drag anything here → auto-captured
```

---

## Features

### Clipboard History Engine

| Feature | Description |
|---|---|
| **Automatic Capture** | Monitors `NSPasteboard` every 0.5s — every copy is captured |
| **Smart Deduplication** | FNV-1a content hashing prevents duplicate entries |
| **Source Awareness** | Records which app you copied from (Safari, VS Code, Terminal...) |
| **Persistent History** | Survives app restart — stored in `~/Library/Application Support/DropVault/` |
| **5,000 Item Limit** | Configurable cap with automatic oldest-item pruning |
| **Rich Previews** | Images rendered inline, code in monospace, links with domain badges, colors with swatches |

### Floating Drop Zone

| Feature | Description |
|---|---|
| **Always-On-Top Panel** | `NSPanel` floating above all windows, movable anywhere |
| **Drag Anything** | Files, images, text, URLs from any app — all accepted |
| **Visual Feedback** | Expands and glows when a drag enters, shows success checkmark |
| **Instant Capture** | Dropped items appear immediately in history |
| **Toggle** | `Cmd+Shift+D` to show/hide |

### Automatic Classification Engine

Content is automatically categorized using **deterministic, rule-based classification** — no AI, no cloud:

| Category | Detection Rules |
|---|---|
| **Code** | Language keywords (`func`, `def`, `class`, `const`...), syntax patterns (braces, semicolons, indentation), markdown code fences |
| **Links** | `http://`, `https://`, `www.` URL patterns |
| **Colors** | Hex (`#FF5733`), `rgb()`, `rgba()`, `hsl()`, `hsla()` |
| **Images** | Image data on clipboard, image file extensions (PNG, JPG, GIF, WebP, HEIC...) |
| **Files** | File URL references from Finder or other apps |
| **Notes** | Plain text that doesn't match other categories |

### Visual Card System

Every clipboard item is displayed as a **premium glass card**:

- **Translucent material background** (`.ultraThinMaterial`)
- **Hover lift animation** with spring physics
- **Category-colored icon badge** (green=code, blue=links, purple=images...)
- **Source app label** (Safari, VS Code, Terminal...)
- **Relative timestamps** ("just now", "5m ago", "2h ago")
- **Pin / Favorite indicators**
- **Quick actions on hover**: Copy, Pin, Favorite, Delete
- **Context menu**: Full actions + Move to Shelf

### Organization & Retrieval

| Feature | Description |
|---|---|
| **Sidebar Filters** | All, Recent, Pinned, Favorites + every category |
| **Full-Text Search** | Instant search across title, content, source app, tags, URLs |
| **Shelves** | Create named collections (e.g., "Research", "Design Assets") |
| **Tags** | Add custom tags to any item |
| **Pin & Favorite** | Keep important items always accessible |
| **Rename** | Double-click title in inspector to rename |

### Inspector Panel

When you select an item, the right panel shows:

- **Full-size preview** (code with monospace, images scaled, colors as swatches)
- **Metadata**: Created date, source app, file size, category
- **Tags**: View and add tags with flow layout
- **Actions**: Copy to Clipboard, Pin/Unpin, Favorite, Delete

### Keyboard Shortcuts

| Shortcut | Action |
|---|---|
| `Cmd+Shift+D` | Toggle floating drop zone |
| `Cmd+Shift+Delete` | Clear all non-pinned history |

---

## Architecture

### Project Structure

```
dropvault/
├── Package.swift                          # SPM manifest — macOS 14+
├── Sources/DropVault/
│   ├── DropVaultApp.swift                 # @main entry, scene setup, settings
│   ├── Models/
│   │   ├── VaultItem.swift                # Core data model (Codable, Hashable)
│   │   ├── VaultCategory.swift            # 9 categories with icons & colors
│   │   └── Shelf.swift                    # Named collections
│   ├── Services/
│   │   ├── ClipboardObserver.swift        # NSPasteboard polling engine
│   │   ├── ClassificationEngine.swift     # Rule-based content classifier
│   │   └── PersistenceManager.swift       # JSON file persistence
│   ├── ViewModels/
│   │   └── VaultStore.swift               # Central ObservableObject store
│   └── Views/
│       ├── ContentView.swift              # 3-column NavigationSplitView
│       ├── SidebarView.swift              # Category/shelf navigation
│       ├── HistoryView.swift              # LazyVGrid card layout
│       ├── ItemCardView.swift             # Glass card with hover effects
│       ├── ItemDetailView.swift           # Inspector panel + FlowLayout
│       ├── SearchBarView.swift            # Live search with clear button
│       ├── DropZoneView.swift             # Drop target SwiftUI view
│       └── FloatingDropZoneWindow.swift   # NSPanel controller
├── Resources/
│   ├── AppIcon.svg                        # Vector logo source
│   ├── AppIcon.icns                       # macOS icon (all sizes)
│   ├── Info.plist                         # App bundle metadata
│   └── DropVault.entitlements             # Code signing entitlements
└── scripts/
    ├── build-sign-notarize.sh             # Full pipeline: build → sign → DMG → notarize
    └── make-icns.sh                       # SVG → iconset → icns converter
```

### Technology Stack

| Layer | Technology |
|---|---|
| **Language** | Swift 5.9 |
| **UI Framework** | SwiftUI |
| **AppKit Interop** | NSPanel (floating drop zone), NSPasteboard (clipboard), NSWorkspace (source app) |
| **Build System** | Swift Package Manager (no Xcode required) |
| **Persistence** | JSON files in `~/Library/Application Support/DropVault/` |
| **Image Storage** | PNG files in app support `assets/` directory |
| **Hashing** | FNV-1a 64-bit (fast, deterministic deduplication) |
| **Signing** | `codesign` with Developer ID + hardened runtime |
| **Notarization** | `xcrun notarytool` (Apple notary service) |
| **Distribution** | DMG with stapled notarization ticket |

### Data Flow

```
                    ┌──────────────┐
                    │  NSPasteboard │ ← User copies something
                    └──────┬───────┘
                           │ poll every 0.5s
                    ┌──────▼───────┐
                    │  Clipboard   │
                    │  Observer    │ → detects changeCount delta
                    └──────┬───────┘
                           │ extract text / image / file URL
                    ┌──────▼───────┐
                    │ Classification│
                    │   Engine     │ → code? link? color? image? note?
                    └──────┬───────┘
                           │ create VaultItem
                    ┌──────▼───────┐
                    │  VaultStore  │ → dedup → insert → persist
                    └──────┬───────┘
                           │ @Published update
              ┌────────────┼────────────┐
              ▼            ▼            ▼
         SidebarView  HistoryView  ItemDetailView
         (filters)    (card grid)  (inspector)
```

### Data Model

```swift
struct VaultItem: Identifiable, Codable, Hashable {
    let id: UUID
    var createdAt: Date
    var updatedAt: Date
    var category: VaultCategory       // .code, .images, .links, .files, .notes, .colors...
    var sourceApp: String?            // "Safari", "VS Code", "Terminal"...
    var title: String
    var previewText: String?          // First 300 chars for display
    var rawText: String?              // Full original text
    var fileURL: URL?                 // For file/folder references
    var imageAssetPath: String?       // Filename in assets directory
    var linkURL: URL?                 // Parsed URL for link items
    var isPinned: Bool
    var isFavorite: Bool
    var tags: [String]
    var shelfID: UUID?                // Optional shelf assignment
    var contentHash: String           // FNV-1a hash for dedup
    var sizeBytes: Int?
}
```

---

## Installation

### Download (Recommended)

1. Download the latest DMG from [**Releases**](https://github.com/Worth-Doing/dropvault/releases/latest)
2. Open the DMG
3. Drag **DropVault.app** into **Applications**
4. Launch DropVault
5. The floating drop zone appears at the right edge of your screen

> The app is **signed and notarized** by Apple — no Gatekeeper warnings.

### Build from Source

**Requirements:** macOS 14+, Swift 5.9+ (included with Xcode Command Line Tools)

```bash
# Clone
git clone https://github.com/Worth-Doing/dropvault.git
cd dropvault

# Build (debug)
swift build

# Build (release) and create .app bundle
swift build -c release
bash build.sh

# Run
open DropVault.app
```

### Build + Sign + Notarize

If you have an Apple Developer ID certificate:

```bash
# Edit signing credentials in scripts/build-sign-notarize.sh, then:
bash scripts/build-sign-notarize.sh
```

This produces a signed, notarized DMG ready for distribution.

---

## Usage

### Basic Workflow

1. **Copy anything** — text, code, URLs, images — DropVault captures it automatically
2. **Browse history** — visual card grid organized by category
3. **Search** — type to instantly filter across all content
4. **Re-copy** — click any card's copy button or use the inspector
5. **Pin important items** — they persist even when history is cleared

### Drop Zone Workflow

1. Press `Cmd+Shift+D` or use the menu to toggle the floating drop zone
2. **Drag files, images, text, or links** from any app onto the drop zone
3. Content is captured, classified, and added to your vault instantly
4. The drop zone glows and animates to confirm receipt

### Organization

- **Sidebar filters**: Click any category to filter (Code, Images, Links, Files, Notes, Colors)
- **Create shelves**: Click "New Shelf" in the sidebar to create named collections
- **Tag items**: Open the inspector, type a tag name, press Enter
- **Pin items**: Right-click → Pin, or hover and click the pin button

---

## Privacy & Trust

DropVault is built with a **local-first philosophy**:

| Principle | Implementation |
|---|---|
| **No cloud** | All data stored locally in `~/Library/Application Support/DropVault/` |
| **No analytics** | Zero telemetry, zero tracking, zero network calls |
| **No AI** | Classification is purely rule-based, runs locally |
| **Transparent storage** | JSON files you can inspect, backup, or delete |
| **User control** | Clear history, delete items, configure limits |

---

## Configuration

### Settings (via menu bar → DropVault → Settings)

| Setting | Default | Options |
|---|---|---|
| Show Drop Zone on launch | Yes | Yes / No |
| Max history items | 5,000 | 500 / 1,000 / 2,500 / 5,000 / 10,000 |

### Storage Location

```
~/Library/Application Support/DropVault/
├── items.json          # Clipboard history (metadata + text content)
├── shelves.json        # Shelf definitions
└── assets/             # Image files (PNG)
    ├── <uuid>.png
    └── ...
```

---

## Roadmap

### Phase 1 — Foundation (Done)

- [x] App structure with SPM (no Xcode)
- [x] Core data models (VaultItem, VaultCategory, Shelf)
- [x] Clipboard observation engine (NSPasteboard polling)
- [x] Content normalization (text, URLs, images, files)
- [x] JSON persistence in Application Support
- [x] FNV-1a deduplication

### Phase 2 — History UI (Done)

- [x] Three-column NavigationSplitView layout
- [x] Sidebar with categories, shelves, quick filters
- [x] LazyVGrid card view with adaptive columns
- [x] Glass material card design with hover animations
- [x] Full-text search with instant filtering
- [x] Inspector panel with preview, metadata, tags, actions

### Phase 3 — Floating Drop Zone (Done)

- [x] NSPanel floating overlay
- [x] Accept files, text, links, images via drag-and-drop
- [x] Animated drag states (idle, hover, receiving, success)
- [x] Auto-classification of dropped content

### Phase 4 — Classification & Organization (Done)

- [x] Rule-based category engine (code, links, colors, images, files, notes)
- [x] Auto-grouping by category
- [x] Tags and shelves
- [x] Category icons and color coding

### Phase 5 — Fast Reuse (Done)

- [x] One-click re-copy to clipboard
- [x] Pin / Favorite system
- [x] Context menu actions
- [x] Keyboard shortcuts
- [x] Quick hover actions

### Future

- [ ] Smart duplicate collapsing with usage counts
- [ ] Favorite domains and source grouping
- [ ] Batch actions (multi-select tag, move, delete)
- [ ] Quick collections (Today's Links, Coding Session...)
- [ ] Menu bar compact mode
- [ ] Mini overlay near cursor
- [ ] Clipboard privacy mode (exclude sensitive apps)
- [ ] Temporary self-expiring items
- [ ] macOS Shortcuts integration
- [ ] Syntax highlighting for code previews
- [ ] Rich text (RTFD) support
- [ ] iCloud sync (optional)

---

## Technical Details

### Clipboard Observation

```swift
// Polls NSPasteboard.general.changeCount every 0.5 seconds
// Extracts content in priority order:
//   1. File URLs (NSURL with fileURLsOnly option)
//   2. Image data (TIFF or PNG representation)
//   3. String content (plain text, URLs, code)
// Records frontmost application as source via NSWorkspace
```

### Content Hash (FNV-1a 64-bit)

```swift
// Deterministic, fast hash for deduplication
var hash: UInt64 = 14695981039346656037   // FNV offset basis
for byte in data {
    hash ^= UInt64(byte)
    hash &*= 1099511628211               // FNV prime
}
```

### Classification Rules (Summary)

```
Input text
  ├── matches #hex / rgb() / hsl()  → Colors
  ├── matches http:// / www.        → Links
  ├── ≥2 code keywords OR ≥2 syntax patterns OR ``` → Code
  └── else                          → Notes

File input
  ├── image extension (png, jpg, gif, webp, heic...) → Images
  └── else                          → Files
```

### Drop Zone Window

```swift
// NSPanel with:
//   styleMask: [.borderless, .nonactivatingPanel, .fullSizeContentView]
//   level: .floating
//   collectionBehavior: [.canJoinAllSpaces, .transient]
//   isMovableByWindowBackground: true
//   backgroundColor: .clear
```

---

## Requirements

| Requirement | Minimum |
|---|---|
| **macOS** | 14.0 (Sonoma) |
| **Swift** | 5.9 |
| **Xcode CLI Tools** | Required for `swift build` |
| **Xcode.app** | Not required |
| **Architecture** | Apple Silicon + Intel (universal via SPM) |

---

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---

<p align="center">
  <strong>DropVault</strong> — Drag, Store, Reuse. Instantly.<br/>
  <sub>Built with Swift + SwiftUI. No Xcode. No cloud. No compromise.</sub>
</p>
