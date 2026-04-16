import SwiftUI

@main
struct DropVaultApp: App {
    @StateObject private var store = VaultStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .onAppear { store.setupDropZone() }
                .frame(minWidth: 900, minHeight: 600)
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified(showsTitle: true))
        .defaultSize(width: 1100, height: 720)
        .commands {
            CommandGroup(after: .newItem) {
                Button("Toggle Drop Zone") { store.toggleDropZone() }
                    .keyboardShortcut("d", modifiers: [.command, .shift])

                Button("New Shelf\u{2026}") {
                    NotificationCenter.default.post(name: .showNewShelfSheet, object: nil)
                }
                .keyboardShortcut("n", modifiers: [.command, .shift])
            }

            CommandGroup(after: .pasteboard) {
                Button("Copy Selected Item") {
                    if let item = store.selectedItem {
                        store.copyItemToClipboard(item)
                    }
                }
                .keyboardShortcut("c", modifiers: [.command])

                Divider()

                Button("Toggle Clipboard Monitoring") { store.toggleMonitoring() }
                    .keyboardShortcut("m", modifiers: [.command, .shift])

                Divider()

                Button("Clear History") { store.clearNonPinned() }
                    .keyboardShortcut(.delete, modifiers: [.command, .shift])
            }

            CommandGroup(replacing: .saveItem) {
                Button("Export Data\u{2026}") { store.exportData() }
                    .keyboardShortcut("e", modifiers: [.command])
            }
        }

        Settings {
            SettingsView()
                .environmentObject(store)
        }

        MenuBarExtra {
            MenuBarContent(store: store)
        } label: {
            Image(systemName: "clipboard")
        }
        .menuBarExtraStyle(.menu)
    }
}

// MARK: - Menu Bar Content

struct MenuBarContent: View {
    @ObservedObject var store: VaultStore

    var body: some View {
        if store.items.isEmpty {
            Text("No items yet")
                .foregroundStyle(.secondary)
        } else {
            ForEach(Array(store.items.prefix(10))) { item in
                Button {
                    store.copyItemToClipboard(item)
                } label: {
                    HStack {
                        Image(systemName: item.category.systemImage)
                        Text(item.title)
                            .lineLimit(1)
                    }
                }
            }
            if store.items.count > 10 {
                Text("\(store.items.count - 10) more items\u{2026}")
                    .foregroundStyle(.secondary)
            }
        }

        Divider()

        Toggle("Clipboard Monitoring", isOn: Binding(
            get: { store.isMonitoring },
            set: { _ in store.toggleMonitoring() }
        ))

        Button("Toggle Drop Zone") {
            store.toggleDropZone()
        }

        Divider()

        Button("Open DropVault") {
            NSApp.activate(ignoringOtherApps: true)
        }

        Button("Quit DropVault") {
            NSApp.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}

// MARK: - Notifications

extension Notification.Name {
    static let showNewShelfSheet = Notification.Name("showNewShelfSheet")
}
