import SwiftUI

/// A dark pill at the bottom of the screen confirming the last action.
struct BannerView: View {
    let banner: Banner
    let onUndo: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text(banner.message)
                .font(.subheadline)
                .frame(maxWidth: .infinity, alignment: .leading)
            if banner.offersUndo {
                Button("Undo") { onUndo() }
                    .font(.subheadline.weight(.semibold))
                    .buttonStyle(.bordered)
                    .tint(Color.white)
            }
        }
        .foregroundStyle(.white)
        .padding(.vertical, 10)
        .padding(.horizontal, 16)
        .background(Color.black.opacity(0.88), in: RoundedRectangle(cornerRadius: 14))
        .shadow(radius: 10, y: 4)
        .padding(.horizontal)
        .padding(.bottom, 8)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}

extension View {
    /// Shows a banner at the bottom that hides itself after a few seconds.
    func banner(
        _ banner: Banner?,
        onUndo: @escaping () -> Void,
        onDismiss: @escaping (Banner) -> Void
    ) -> some View {
        overlay(alignment: .bottom) {
            if let banner {
                BannerView(banner: banner, onUndo: onUndo)
                    .task(id: banner.id) {
                        try? await Task.sleep(for: .seconds(4))
                        onDismiss(banner)
                    }
            }
        }
        .animation(.snappy, value: banner)
    }
}
