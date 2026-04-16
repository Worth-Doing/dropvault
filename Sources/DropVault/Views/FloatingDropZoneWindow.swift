import AppKit
import SwiftUI

final class FloatingDropZoneController {
    private var panel: NSPanel?
    private let store: VaultStore

    init(store: VaultStore) {
        self.store = store
    }

    func show() {
        guard panel == nil else {
            panel?.orderFront(nil)
            return
        }

        let p = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 160, height: 140),
            styleMask: [.borderless, .nonactivatingPanel, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        p.isOpaque = false
        p.backgroundColor = .clear
        p.level = .floating
        p.collectionBehavior = [.canJoinAllSpaces, .transient]
        p.isMovableByWindowBackground = true
        p.hasShadow = false
        p.titleVisibility = .hidden
        p.titlebarAppearsTransparent = true

        let hostView = NSHostingView(
            rootView: DropZoneView().environmentObject(store)
        )
        p.contentView = hostView

        // Position at right edge of main screen
        if let screen = NSScreen.main {
            let frame = screen.visibleFrame
            let x = frame.maxX - 180
            let y = frame.midY - 70
            p.setFrameOrigin(NSPoint(x: x, y: y))
        }

        p.orderFront(nil)
        self.panel = p
    }

    func hide() {
        panel?.orderOut(nil)
        panel = nil
    }

    func toggle() {
        if let p = panel, p.isVisible { hide() } else { show() }
    }

    var isVisible: Bool { panel?.isVisible ?? false }
}
