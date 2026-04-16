import SwiftUI

struct MainVaultView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        NavigationSplitView {
            SidebarView()
        } content: {
            CredentialListView()
        } detail: {
            if let selectedID = appState.selectedCredentialID,
               let credential = appState.credentials.first(where: { $0.id == selectedID }) {
                CredentialDetailView(credential: credential)
                    .id(credential.id) // Force view refresh when selection changes
            } else {
                noSelectionView
            }
        }
        .navigationSplitViewStyle(.balanced)
        .frame(minWidth: 900, minHeight: 600)
        .overlay(alignment: .top) {
            CopiedToast(
                fieldName: appState.clipboardManager.copiedFieldName,
                isVisible: appState.clipboardManager.showCopiedFeedback
            )
            .padding(.top, 8)
            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: appState.clipboardManager.showCopiedFeedback)
        }
        .overlay(alignment: .bottom) {
            if let error = appState.errorMessage {
                errorBanner(error)
            }
        }
    }

    private var noSelectionView: some View {
        VStack(spacing: 14) {
            Image(systemName: "shield.lefthalf.filled")
                .font(.system(size: 44))
                .foregroundStyle(.quaternary)
            Text("Select a credential")
                .font(.title3)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)
            Text("Choose an item from the list, or press ⌘N to add one.")
                .font(.callout)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            Text(message)
                .font(.caption)
                .lineLimit(2)
            Spacer()
            Button {
                withAnimation { appState.errorMessage = nil }
            } label: {
                Image(systemName: "xmark")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.orange.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .padding(12)
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .animation(.spring(response: 0.3), value: appState.errorMessage)
    }
}
