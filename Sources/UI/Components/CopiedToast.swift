import SwiftUI

struct CopiedToast: View {
    let fieldName: String
    let isVisible: Bool

    var body: some View {
        if isVisible {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .font(.callout)
                Text("\(fieldName) copied")
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            .shadow(color: .black.opacity(0.08), radius: 12, y: 6)
            .transition(.move(edge: .top).combined(with: .opacity).combined(with: .scale(scale: 0.9)))
        }
    }
}
