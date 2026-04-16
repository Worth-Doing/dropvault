import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: VaultStore
    @AppStorage("showDropZoneOnLaunch") private var showDropZone = true
    @AppStorage("maxHistoryItems") private var maxItems = 5000
    @AppStorage("autoStartMonitoring") private var autoStartMonitoring = true

    var body: some View {
        TabView {
            generalTab
                .tabItem { Label("General", systemImage: "gear") }

            storageTab
                .tabItem { Label("Storage", systemImage: "internaldrive") }

            shortcutsTab
                .tabItem { Label("Shortcuts", systemImage: "command") }

            aboutTab
                .tabItem { Label("About", systemImage: "info.circle") }
        }
        .frame(width: 500, height: 340)
    }

    // MARK: - General

    private var generalTab: some View {
        Form {
            Section {
                Toggle("Show floating drop zone on launch", isOn: $showDropZone)
                Toggle("Auto-start clipboard monitoring", isOn: $autoStartMonitoring)
            } header: {
                Text("Behavior")
            }

            Section {
                HStack {
                    Circle()
                        .fill(store.isMonitoring ? Color.green : Color.red)
                        .frame(width: 8, height: 8)
                    Text(store.isMonitoring ? "Clipboard monitoring is active" : "Clipboard monitoring is paused")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button(store.isMonitoring ? "Pause" : "Resume") {
                        store.toggleMonitoring()
                    }
                    .controlSize(.small)
                }
            } header: {
                Text("Status")
            }
        }
        .formStyle(.grouped)
        .padding()
    }

    // MARK: - Storage

    private var storageTab: some View {
        Form {
            Section {
                Picker("Maximum history items", selection: $maxItems) {
                    Text("500").tag(500)
                    Text("1,000").tag(1000)
                    Text("2,500").tag(2500)
                    Text("5,000").tag(5000)
                    Text("10,000").tag(10000)
                }
            } header: {
                Text("Limits")
            }

            Section {
                HStack {
                    Text("Stored items")
                    Spacer()
                    Text("\(store.items.count)")
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
                HStack {
                    Text("Storage size")
                    Spacer()
                    Text(ByteCountFormatter.string(fromByteCount: PersistenceManager.shared.storageSizeBytes, countStyle: .file))
                        .foregroundStyle(.secondary)
                }
            } header: {
                Text("Usage")
            }

            Section {
                HStack(spacing: 12) {
                    Button("Export Data\u{2026}") {
                        store.exportData()
                    }
                    Button("Import Data\u{2026}") {
                        store.importData()
                    }
                }

                Button("Clear Non-Pinned Items", role: .destructive) {
                    store.clearNonPinned()
                }
            } header: {
                Text("Data Management")
            }
        }
        .formStyle(.grouped)
        .padding()
    }

    // MARK: - Shortcuts

    private var shortcutsTab: some View {
        Form {
            Section {
                shortcutRow("Toggle Drop Zone", shortcut: "\u{2318}\u{21E7}D")
                shortcutRow("Clear History", shortcut: "\u{2318}\u{21E7}\u{232B}")
                shortcutRow("Copy Selected Item", shortcut: "\u{2318}C")
                shortcutRow("Delete Selected Item", shortcut: "\u{232B}")
                shortcutRow("New Shelf", shortcut: "\u{2318}\u{21E7}N")
                shortcutRow("Export Data", shortcut: "\u{2318}E")
                shortcutRow("Toggle Monitoring", shortcut: "\u{2318}\u{21E7}M")
            } header: {
                Text("Keyboard Shortcuts")
            }
        }
        .formStyle(.grouped)
        .padding()
    }

    private func shortcutRow(_ label: String, shortcut: String) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text(shortcut)
                .font(.system(size: 12, design: .monospaced))
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(.quaternary)
                .clipShape(RoundedRectangle(cornerRadius: 5))
        }
    }

    // MARK: - About

    private var aboutTab: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "square.and.arrow.down.on.square.fill")
                .font(.system(size: 48))
                .foregroundStyle(.tint)

            Text("DropVault")
                .font(.title.bold())

            Text("Version 2.0.0")
                .foregroundStyle(.secondary)

            Text("A premium clipboard manager and drop zone\nfor macOS power users.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .font(.callout)

            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding()
    }
}
