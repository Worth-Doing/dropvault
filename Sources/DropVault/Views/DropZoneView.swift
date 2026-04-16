import SwiftUI
import UniformTypeIdentifiers

struct DropZoneView: View {
    @EnvironmentObject var store: VaultStore
    @State private var isDragTargeted = false
    @State private var showSuccess = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(isDragTargeted ? 0.25 : 0.12),
                        radius: isDragTargeted ? 16 : 8)

            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(
                    isDragTargeted
                        ? Color.accentColor
                        : Color.white.opacity(0.15),
                    lineWidth: isDragTargeted ? 2 : 1
                )

            VStack(spacing: 10) {
                if showSuccess {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(.green)
                        .transition(.scale.combined(with: .opacity))
                } else if isDragTargeted {
                    Image(systemName: "arrow.down.circle")
                        .font(.system(size: 28, weight: .light))
                        .foregroundStyle(Color.accentColor)
                    Text("Drop here")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                } else {
                    Image(systemName: "square.and.arrow.down.on.square")
                        .font(.system(size: 22, weight: .light))
                        .foregroundStyle(.secondary)
                    Text("DropVault")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.tertiary)
                }
            }
            .animation(.spring(response: 0.3), value: isDragTargeted)
            .animation(.spring(response: 0.3), value: showSuccess)
        }
        .frame(width: isDragTargeted ? 150 : 110, height: isDragTargeted ? 130 : 90)
        .scaleEffect(isDragTargeted ? 1.04 : 1.0)
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: isDragTargeted)
        .onDrop(of: [.fileURL, .url, .plainText, .image, .tiff, .png],
                isTargeted: $isDragTargeted) { providers in
            let ok = store.handleDrop(providers: providers)
            if ok {
                showSuccess = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    withAnimation { showSuccess = false }
                }
            }
            return ok
        }
    }
}
