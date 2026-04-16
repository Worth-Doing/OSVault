import SwiftUI
import UniformTypeIdentifiers

struct CredentialListView: View {
    @EnvironmentObject var appState: AppState
    @State private var showAddSheet = false
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            // Search bar
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.tertiary)
                    .font(.callout)
                TextField("Search vault...", text: $appState.searchText)
                    .textFieldStyle(.plain)
                    .font(.callout)
                    .focused($isSearchFocused)
                if !appState.searchText.isEmpty {
                    Button {
                        appState.searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.tertiary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(.bar)

            Divider()

            if appState.filteredCredentials.isEmpty {
                emptyState
            } else {
                List(appState.filteredCredentials, selection: $appState.selectedCredentialID) { credential in
                    CredentialRow(credential: credential)
                        .tag(credential.id)
                        .contextMenu {
                            credentialContextMenu(credential)
                        }
                }
                .listStyle(.inset)
            }
        }
        .frame(minWidth: 270, idealWidth: 330)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showAddSheet = true
                } label: {
                    Image(systemName: "plus")
                }
                .help("Add Credential (⌘N)")
            }
        }
        .sheet(isPresented: $showAddSheet) {
            CredentialEditorView(mode: .add)
                .environmentObject(appState)
        }
        .onReceive(NotificationCenter.default.publisher(for: .addCredential)) { _ in
            showAddSheet = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .focusSearch)) { _ in
            isSearchFocused = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .exportJSON)) { _ in
            exportFile(format: .json)
        }
        .onReceive(NotificationCenter.default.publisher(for: .exportCSV)) { _ in
            exportFile(format: .csv)
        }
    }

    // MARK: - Context Menu

    @ViewBuilder
    private func credentialContextMenu(_ credential: CredentialEntry) -> some View {
        if !credential.username.isEmpty {
            Button {
                appState.clipboardManager.copy(credential.username, fieldName: "Username", clearAfter: appState.settings.clipboardClearTimeout)
            } label: {
                Label("Copy Username", systemImage: "person")
            }
        }
        if !credential.email.isEmpty {
            Button {
                appState.clipboardManager.copy(credential.email, fieldName: "Email", clearAfter: appState.settings.clipboardClearTimeout)
            } label: {
                Label("Copy Email", systemImage: "envelope")
            }
        }
        if !credential.password.isEmpty {
            Button {
                appState.clipboardManager.copy(credential.password, fieldName: "Password", clearAfter: appState.settings.clipboardClearTimeout)
                appState.markUsed(credential)
            } label: {
                Label("Copy Password", systemImage: "key")
            }
        }
        if !credential.url.isEmpty {
            Divider()
            Button {
                if let url = URL(string: credential.url) {
                    NSWorkspace.shared.open(url)
                }
            } label: {
                Label("Open URL", systemImage: "arrow.up.right.square")
            }
        }

        Divider()

        Button {
            appState.toggleFavorite(credential)
        } label: {
            Label(credential.isFavorite ? "Remove from Favorites" : "Add to Favorites",
                  systemImage: credential.isFavorite ? "star.slash" : "star")
        }

        Button {
            appState.duplicateCredential(credential)
        } label: {
            Label("Duplicate", systemImage: "doc.on.doc")
        }

        Divider()

        Button(role: .destructive) {
            appState.deleteCredential(credential)
        } label: {
            Label("Delete", systemImage: "trash")
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 14) {
            Spacer()
            Image(systemName: appState.searchText.isEmpty ? "lock.shield" : "magnifyingglass")
                .font(.system(size: 32))
                .foregroundStyle(.tertiary)

            if appState.searchText.isEmpty {
                Text("No Credentials Yet")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Text("Press ⌘N to add your first credential.")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            } else {
                Text("No Results")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Text("No credentials match \"\(appState.searchText)\"")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Export

    private func exportFile(format: ExportFormat) {
        let panel = NSSavePanel()
        panel.canCreateDirectories = true
        panel.nameFieldStringValue = format == .json ? "OSVault-export.json" : "OSVault-export.csv"
        panel.allowedContentTypes = format == .json ? [.json] : [.commaSeparatedText]

        guard panel.runModal() == .OK, let url = panel.url else { return }

        do {
            let data: Data
            if format == .json {
                data = try appState.storage.exportJSON(credentials: appState.credentials)
            } else {
                data = appState.storage.exportCSV(credentials: appState.credentials)
            }
            try data.write(to: url, options: .atomic)
        } catch {
            appState.errorMessage = "Export failed: \(error.localizedDescription)"
        }
    }

    private enum ExportFormat { case json, csv }
}

// MARK: - Credential Row

struct CredentialRow: View {
    let credential: CredentialEntry
    @EnvironmentObject var appState: AppState

    var body: some View {
        HStack(spacing: 10) {
            CategoryIcon(category: credential.category, size: 16)
                .frame(width: 30, height: 30)
                .background(.quaternary.opacity(0.5))
                .clipShape(RoundedRectangle(cornerRadius: 7))

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(credential.title.isEmpty ? "Untitled" : credential.title)
                        .font(.system(.body, weight: .medium))
                        .lineLimit(1)

                    if credential.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(.yellow)
                    }
                }

                if !credential.username.isEmpty || !credential.email.isEmpty {
                    Text(credential.username.isEmpty ? credential.email : credential.username)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 4)

            // Quality indicators
            HStack(spacing: 4) {
                if isPasswordReused {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(.orange)
                        .help("Password reused")
                }
                if isPasswordWeak {
                    Image(systemName: "shield.slash")
                        .font(.system(size: 10))
                        .foregroundStyle(.red)
                        .help("Weak password")
                }
            }
        }
        .padding(.vertical, 2)
        .contentShape(Rectangle())
        .accessibilityLabel("\(credential.title), \(credential.category)")
    }

    private var isPasswordReused: Bool {
        appState.reusedPasswords.contains(credential.password) && !credential.password.isEmpty
    }

    private var isPasswordWeak: Bool {
        !credential.password.isEmpty && PasswordStrength.evaluate(credential.password) <= .weak
    }
}
