import SwiftUI

@main
struct OSVaultApp: App {
    @StateObject private var appState = AppState()
    @State private var showGenerator = false
    @State private var showImporter = false
    @State private var columnVisibility: NavigationSplitViewVisibility = .all

    var body: some Scene {
        WindowGroup {
            contentView
                .environmentObject(appState)
                .animation(.easeInOut(duration: 0.35), value: appState.vaultState)
                .onAppear { configureWindow() }
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified(showsTitle: true))
        .defaultSize(width: 1060, height: 720)
        .commands {
            // File menu
            CommandGroup(after: .newItem) {
                if appState.vaultState == .unlocked {
                    Button("New Credential") {
                        NotificationCenter.default.post(name: .addCredential, object: nil)
                    }
                    .keyboardShortcut("n", modifiers: .command)

                    Divider()

                    Button("Import...") {
                        showImporter = true
                    }
                    .keyboardShortcut("i", modifiers: [.command, .shift])

                    Menu("Export") {
                        Button("Export as JSON...") {
                            NotificationCenter.default.post(name: .exportJSON, object: nil)
                        }
                        Button("Export as CSV...") {
                            NotificationCenter.default.post(name: .exportCSV, object: nil)
                        }
                    }
                }
            }

            // View menu
            CommandGroup(after: .toolbar) {
                if appState.vaultState == .unlocked {
                    Button("Password Generator") {
                        showGenerator.toggle()
                    }
                    .keyboardShortcut("g", modifiers: [.command, .shift])

                    Divider()

                    Button("Lock Vault") {
                        appState.lockVault()
                    }
                    .keyboardShortcut("l", modifiers: .command)
                }
            }

            // Edit menu — search
            CommandGroup(after: .pasteboard) {
                if appState.vaultState == .unlocked {
                    Button("Find...") {
                        NotificationCenter.default.post(name: .focusSearch, object: nil)
                    }
                    .keyboardShortcut("f", modifiers: .command)
                }
            }
        }

        Settings {
            SettingsView()
                .environmentObject(appState)
        }
    }

    @ViewBuilder
    private var contentView: some View {
        switch appState.vaultState {
        case .noVault:
            OnboardingView()
        case .locked:
            UnlockView()
        case .unlocked:
            MainVaultView()
                .sheet(isPresented: $showGenerator) {
                    PasswordGeneratorView()
                }
                .fileImporter(
                    isPresented: $showImporter,
                    allowedContentTypes: [.json, .commaSeparatedText],
                    allowsMultipleSelection: false
                ) { result in
                    handleImport(result)
                }
        }
    }

    private func configureWindow() {
        if let window = NSApplication.shared.windows.first {
            window.setContentSize(NSSize(width: 1060, height: 720))
            window.minSize = NSSize(width: 900, height: 600)
            window.title = "OSVault"
            window.center()
        }
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        guard case .success(let urls) = result, let url = urls.first else { return }
        do {
            let data = try Data(contentsOf: url)
            let entries: [CredentialEntry]
            if url.pathExtension.lowercased() == "csv" {
                entries = try appState.storage.importCSV(data: data)
            } else {
                entries = try appState.storage.importJSON(data: data)
            }
            appState.importCredentials(entries)
        } catch {
            appState.errorMessage = "Import failed: \(error.localizedDescription)"
        }
    }
}

extension Notification.Name {
    static let addCredential = Notification.Name("addCredential")
    static let focusSearch = Notification.Name("focusSearch")
    static let exportJSON = Notification.Name("exportJSON")
    static let exportCSV = Notification.Name("exportCSV")
}
