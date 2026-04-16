import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: VaultStore
    @State private var columnVisibility: NavigationSplitViewVisibility = .all

    var body: some View {
        ZStack(alignment: .bottom) {
            NavigationSplitView(columnVisibility: $columnVisibility) {
                SidebarView()
            } content: {
                HistoryView()
                    .toolbar {
                        ToolbarItemGroup(placement: .primaryAction) {
                            toolbarContent
                        }
                    }
            } detail: {
                if let item = store.selectedItem {
                    ItemDetailView(item: item)
                } else {
                    emptyDetail
                }
            }
            .frame(minWidth: 900, minHeight: 600)
            .navigationSplitViewStyle(.balanced)

            // Copy confirmation toast
            if store.showCopyConfirmation {
                copyToast
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(100)
            }
        }
    }

    // MARK: - Toolbar

    @ViewBuilder
    private var toolbarContent: some View {
        Picker("View", selection: $store.viewMode) {
            ForEach(ViewMode.allCases) { mode in
                Image(systemName: mode.icon)
                    .tag(mode)
            }
        }
        .pickerStyle(.segmented)
        .frame(width: 80)
        .help("Switch between grid and list view")

        Menu {
            ForEach(SortOrder.allCases) { order in
                Button {
                    store.sortOrder = order
                } label: {
                    HStack {
                        Text(order.rawValue)
                        if store.sortOrder == order {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            Image(systemName: "arrow.up.arrow.down")
        }
        .help("Sort items")

        HStack(spacing: 4) {
            Circle()
                .fill(store.isMonitoring ? Color.green : Color.red.opacity(0.8))
                .frame(width: 7, height: 7)
            Text(store.isMonitoring ? "Monitoring" : "Paused")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .onTapGesture { store.toggleMonitoring() }
        .help(store.isMonitoring ? "Clipboard monitoring is active \u{2014} click to pause" : "Clipboard monitoring is paused \u{2014} click to resume")
    }

    // MARK: - Empty Detail

    private var emptyDetail: some View {
        VStack(spacing: 20) {
            Image(systemName: "square.stack.3d.up.slash")
                .font(.system(size: 52, weight: .ultraLight))
                .foregroundStyle(.quaternary)

            VStack(spacing: 6) {
                Text("No Item Selected")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.secondary)
                Text("Select an item from the list to see its details")
                    .font(.callout)
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.3))
    }

    // MARK: - Copy Toast

    private var copyToast: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
            Text("Copied to clipboard")
                .font(.system(size: 13, weight: .medium))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.ultraThickMaterial)
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
        .padding(.bottom, 20)
    }
}
