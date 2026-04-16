import SwiftUI
import UniformTypeIdentifiers

struct DropZoneView: View {
    @EnvironmentObject var store: VaultStore
    @State private var isDragTargeted = false
    @State private var showSuccess = false

    var body: some View {
        ZStack {
            // Glass background
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.2), radius: isDragTargeted ? 20 : 10)

            // Border glow
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(
                    isDragTargeted ? Color.accentColor : Color.white.opacity(0.2),
                    lineWidth: isDragTargeted ? 2 : 1
                )

            // Content
            VStack(spacing: 12) {
                if showSuccess {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(.green)
                        .transition(.scale.combined(with: .opacity))
                } else if isDragTargeted {
                    Image(systemName: "arrow.down.circle")
                        .font(.system(size: 32, weight: .light))
                        .foregroundStyle(Color.accentColor)
                    Text("Drop here")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.secondary)
                } else {
                    Image(systemName: "square.and.arrow.down.on.square")
                        .font(.system(size: 24, weight: .light))
                        .foregroundStyle(.secondary)
                    Text("DropVault")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.tertiary)
                }
            }
            .animation(.spring(response: 0.3), value: isDragTargeted)
            .animation(.spring(response: 0.3), value: showSuccess)
        }
        .frame(width: isDragTargeted ? 160 : 120, height: isDragTargeted ? 140 : 100)
        .scaleEffect(isDragTargeted ? 1.05 : 1.0)
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: isDragTargeted)
        .onDrop(of: [.fileURL, .url, .plainText, .image, .tiff, .png],
                isTargeted: $isDragTargeted) { providers in
            let ok = store.handleDrop(providers: providers)
            if ok {
                showSuccess = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation { showSuccess = false }
                }
            }
            return ok
        }
    }
}
