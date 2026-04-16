import SwiftUI

@main
struct DropVaultApp: App {
    @StateObject private var store = VaultStore()
    @State private var dropZone: FloatingDropZoneController?

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .onAppear { setupDropZone() }
                .frame(minWidth: 900, minHeight: 600)
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified(showsTitle: true))
        .defaultSize(width: 1100, height: 700)
        .commands {
            CommandGroup(after: .newItem) {
                Button("Toggle Drop Zone") { dropZone?.toggle() }
                    .keyboardShortcut("d", modifiers: [.command, .shift])
            }
            CommandGroup(after: .pasteboard) {
                Button("Clear History") { store.clearNonPinned() }
                    .keyboardShortcut(.delete, modifiers: [.command, .shift])
            }
        }

        Settings {
            SettingsView()
                .environmentObject(store)
        }
    }

    private func setupDropZone() {
        guard dropZone == nil else { return }
        let controller = FloatingDropZoneController(store: store)
        controller.show()
        dropZone = controller
    }
}

// MARK: - Settings

struct SettingsView: View {
    @EnvironmentObject var store: VaultStore
    @AppStorage("showDropZoneOnLaunch") private var showDropZone = true
    @AppStorage("maxHistoryItems") private var maxItems = 5000

    var body: some View {
        TabView {
            Form {
                Toggle("Show Drop Zone on launch", isOn: $showDropZone)
            }
            .padding()
            .tabItem { Label("General", systemImage: "gear") }

            Form {
                Picker("Max history items", selection: $maxItems) {
                    Text("500").tag(500)
                    Text("1,000").tag(1000)
                    Text("2,500").tag(2500)
                    Text("5,000").tag(5000)
                    Text("10,000").tag(10000)
                }
                HStack {
                    Text("Current items: \(store.items.count)")
                        .foregroundStyle(.secondary)
                    Spacer()
                }
            }
            .padding()
            .tabItem { Label("Storage", systemImage: "internaldrive") }

            Form {
                Text("Privacy settings coming in a future update.")
                    .foregroundStyle(.secondary)
            }
            .padding()
            .tabItem { Label("Privacy", systemImage: "lock.shield") }
        }
        .frame(width: 450, height: 250)
    }
}
