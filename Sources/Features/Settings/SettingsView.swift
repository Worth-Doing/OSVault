import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var settings: AppSettings = AppSettings()
    @State private var showChangePassword = false

    var body: some View {
        TabView {
            securityTab
                .tabItem {
                    Label("Security", systemImage: "lock.shield")
                }

            generalTab
                .tabItem {
                    Label("General", systemImage: "gearshape")
                }

            dataTab
                .tabItem {
                    Label("Data", systemImage: "externaldrive")
                }

            aboutTab
                .tabItem {
                    Label("About", systemImage: "info.circle")
                }
        }
        .frame(width: 500, height: 400)
        .onAppear {
            settings = appState.settings
        }
    }

    // MARK: - Security Tab

    private var securityTab: some View {
        Form {
            Section("Auto-Lock") {
                Picker("Lock after inactivity", selection: $settings.autoLockTimeout) {
                    Text("Never").tag(TimeInterval(0))
                    Text("1 minute").tag(TimeInterval(60))
                    Text("5 minutes").tag(TimeInterval(300))
                    Text("15 minutes").tag(TimeInterval(900))
                    Text("30 minutes").tag(TimeInterval(1800))
                    Text("1 hour").tag(TimeInterval(3600))
                }
                .onChange(of: settings.autoLockTimeout) { _, _ in saveSettings() }

                Toggle("Lock when app goes to background", isOn: $settings.lockOnBackground)
                    .onChange(of: settings.lockOnBackground) { _, _ in saveSettings() }

                Toggle("Lock on system sleep", isOn: $settings.lockOnSleep)
                    .onChange(of: settings.lockOnSleep) { _, _ in saveSettings() }
            }

            Section("Clipboard") {
                Picker("Clear clipboard after", selection: $settings.clipboardClearTimeout) {
                    Text("Never").tag(TimeInterval(0))
                    Text("10 seconds").tag(TimeInterval(10))
                    Text("30 seconds").tag(TimeInterval(30))
                    Text("1 minute").tag(TimeInterval(60))
                    Text("2 minutes").tag(TimeInterval(120))
                }
                .onChange(of: settings.clipboardClearTimeout) { _, _ in saveSettings() }
            }

            Section("Master Password") {
                Button("Change Master Password...") {
                    showChangePassword = true
                }
            }
        }
        .formStyle(.grouped)
        .sheet(isPresented: $showChangePassword) {
            ChangePasswordView()
                .environmentObject(appState)
        }
    }

    // MARK: - General Tab

    private var generalTab: some View {
        Form {
            Section("Display") {
                Picker("Sort credentials by", selection: $settings.sortMode) {
                    ForEach(AppSettings.SortMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .onChange(of: settings.sortMode) { _, _ in saveSettings() }

                Toggle("Show password strength warnings", isOn: $settings.showStrengthWarnings)
                    .onChange(of: settings.showStrengthWarnings) { _, _ in saveSettings() }
            }
        }
        .formStyle(.grouped)
    }

    // MARK: - Data Tab

    private var dataTab: some View {
        Form {
            Section("Export") {
                Button("Export as JSON...") {
                    exportFile(format: .json)
                }
                Button("Export as CSV...") {
                    exportFile(format: .csv)
                }
            }

            Section("Import") {
                Button("Import from File...") {
                    importFile()
                }
            }

            Section {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Vault Location")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(appState.storage.vaultFileURL.path)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .textSelection(.enabled)
                }
            }
        }
        .formStyle(.grouped)
    }

    // MARK: - About Tab

    private var aboutTab: some View {
        VStack(spacing: 16) {
            Spacer()

            ZStack {
                Circle()
                    .fill(.blue.opacity(0.08))
                    .frame(width: 80, height: 80)
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(.blue.gradient)
            }

            VStack(spacing: 4) {
                Text("OSVault")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                Text("Version 2.0")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 6) {
                aboutRow("Encryption", value: "AES-256-GCM")
                aboutRow("Key Derivation", value: "PBKDF2-SHA256 (600K)")
                aboutRow("Storage", value: "Local only")
            }
            .padding(.horizontal, 40)

            Spacer()

            Text("Copyright \u{00A9} 2026 Simon-Pierre Boucher")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .padding(.bottom, 8)
        }
        .frame(maxWidth: .infinity)
    }

    private func aboutRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(.primary)
        }
    }

    // MARK: - Actions

    private func saveSettings() {
        appState.updateSettings(settings)
    }

    private func exportFile(format: ExportFormat) {
        let panel = NSSavePanel()
        panel.canCreateDirectories = true
        panel.nameFieldStringValue = format == .json ? "OSVault-export.json" : "OSVault-export.csv"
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

    private func importFile() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [.json, .commaSeparatedText]

        guard panel.runModal() == .OK, let url = panel.url else { return }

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

    private enum ExportFormat { case json, csv }
}

// MARK: - Change Password

struct ChangePasswordView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var newHint = ""
    @State private var errorText = ""
    @State private var isProcessing = false

    var body: some View {
        VStack(spacing: 20) {
            Label("Change Master Password", systemImage: "key.fill")
                .font(.headline)

            VStack(alignment: .leading, spacing: 12) {
                FormField(label: "Current Password") {
                    SecureField("Enter current password", text: $currentPassword)
                        .textFieldStyle(.roundedBorder)
                }

                FormField(label: "New Password") {
                    SecureField("Enter new password", text: $newPassword)
                        .textFieldStyle(.roundedBorder)
                }

                if !newPassword.isEmpty {
                    StrengthMeter(strength: PasswordStrength.evaluate(newPassword))
                }

                FormField(label: "Confirm New Password") {
                    SecureField("Confirm new password", text: $confirmPassword)
                        .textFieldStyle(.roundedBorder)
                }

                FormField(label: "New Hint (optional)") {
                    TextField("Hint", text: $newHint)
                        .textFieldStyle(.roundedBorder)
                }

                if !errorText.isEmpty {
                    Label(errorText, systemImage: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }

            HStack {
                Button("Cancel") { dismiss() }
                    .buttonStyle(.bordered)
                    .keyboardShortcut(.escape, modifiers: [])

                Spacer()

                Button("Change Password") {
                    changePassword()
                }
                .buttonStyle(.borderedProminent)
                .disabled(currentPassword.isEmpty || newPassword.isEmpty || isProcessing)
            }
        }
        .padding(24)
        .frame(width: 420)
    }

    private func changePassword() {
        errorText = ""

        guard newPassword.count >= 8 else {
            errorText = "New password must be at least 8 characters."
            return
        }
        guard newPassword == confirmPassword else {
            errorText = "New passwords do not match."
            return
        }
        guard PasswordStrength.meetsMinimumForMaster(newPassword) else {
            errorText = "Please choose a stronger password."
            return
        }

        isProcessing = true
        let success = appState.changeMasterPassword(
            current: currentPassword,
            new: newPassword,
            hint: newHint.isEmpty ? nil : newHint
        )
        isProcessing = false

        if success {
            dismiss()
        } else {
            errorText = appState.errorMessage ?? "Failed to change password."
        }
    }
}
