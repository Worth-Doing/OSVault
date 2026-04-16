import SwiftUI
import Combine

@MainActor
final class AppState: ObservableObject {
    enum VaultState: Equatable {
        case noVault
        case locked
        case unlocked
    }

    // MARK: - Published State

    @Published var vaultState: VaultState = .noVault
    @Published var credentials: [CredentialEntry] = [] {
        didSet { invalidateCaches() }
    }
    @Published var settings: AppSettings = AppSettings()
    @Published var errorMessage: String?
    @Published var searchText: String = "" {
        didSet { cachedFilteredCredentials = nil }
    }
    @Published var selectedCategory: String? = nil {
        didSet { cachedFilteredCredentials = nil }
    }
    @Published var selectedCredentialID: UUID? = nil
    @Published var showFavoritesOnly: Bool = false {
        didSet { cachedFilteredCredentials = nil }
    }

    // MARK: - Services

    let storage = VaultStorage()
    let clipboardManager = ClipboardManager()
    let lockManager = LockManager()

    // MARK: - Private

    private var masterPassword: String?
    private var cachedFilteredCredentials: [CredentialEntry]?
    private var cachedCategories: [String]?
    private var cachedTags: [String]?
    private var cachedReusedPasswords: Set<String>?
    private var settingsSaveTask: Task<Void, Never>?

    init() {
        determineInitialState()
    }

    // MARK: - State Determination

    func determineInitialState() {
        vaultState = storage.vaultExists ? .locked : .noVault
    }

    // MARK: - Onboarding

    func createVault(masterPassword: String, hint: String?) {
        do {
            try storage.createVault(masterPassword: masterPassword, hint: hint)
            self.masterPassword = masterPassword
            self.credentials = []
            self.settings = AppSettings()
            startLockMonitoring()
            vaultState = .unlocked
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Unlock

    func unlock(masterPassword: String) -> Bool {
        do {
            let valid = try storage.verifyPassword(masterPassword)
            guard valid else {
                errorMessage = "Incorrect master password."
                return false
            }

            let loaded = try storage.loadCredentials(masterPassword: masterPassword)
            self.credentials = loaded
            self.masterPassword = masterPassword

            let loadedSettings = try storage.loadSettings()
            self.settings = loadedSettings

            startLockMonitoring()
            vaultState = .unlocked
            errorMessage = nil
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: - Lock

    func lockVault() {
        credentials = []
        masterPassword = nil
        selectedCredentialID = nil
        searchText = ""
        selectedCategory = nil
        showFavoritesOnly = false
        lockManager.lock()
        vaultState = .locked
    }

    // MARK: - Credential CRUD

    func addCredential(_ entry: CredentialEntry) {
        credentials.append(entry)
        saveVault()
    }

    func updateCredential(_ entry: CredentialEntry) {
        if let index = credentials.firstIndex(where: { $0.id == entry.id }) {
            var updated = entry
            updated.updatedAt = Date()
            credentials[index] = updated
            saveVault()
        }
    }

    func deleteCredential(_ entry: CredentialEntry) {
        credentials.removeAll { $0.id == entry.id }
        if selectedCredentialID == entry.id {
            selectedCredentialID = nil
        }
        saveVault()
    }

    func deleteCredentials(_ entries: [CredentialEntry]) {
        let ids = Set(entries.map(\.id))
        credentials.removeAll { ids.contains($0.id) }
        if let selected = selectedCredentialID, ids.contains(selected) {
            selectedCredentialID = nil
        }
        saveVault()
    }

    func duplicateCredential(_ entry: CredentialEntry) {
        var duplicate = entry
        duplicate.id = UUID()
        duplicate.title = entry.title + " (Copy)"
        duplicate.createdAt = Date()
        duplicate.updatedAt = Date()
        credentials.append(duplicate)
        saveVault()
    }

    func toggleFavorite(_ entry: CredentialEntry) {
        if let index = credentials.firstIndex(where: { $0.id == entry.id }) {
            credentials[index].isFavorite.toggle()
            credentials[index].updatedAt = Date()
            saveVault()
        }
    }

    func markUsed(_ entry: CredentialEntry) {
        if let index = credentials.firstIndex(where: { $0.id == entry.id }) {
            credentials[index].lastUsedAt = Date()
            saveVault()
        }
    }

    // MARK: - Import

    func importCredentials(_ newEntries: [CredentialEntry]) {
        credentials.append(contentsOf: newEntries)
        saveVault()
    }

    // MARK: - Settings (debounced save)

    func updateSettings(_ newSettings: AppSettings) {
        self.settings = newSettings
        lockManager.updateSettings(newSettings)
        cachedFilteredCredentials = nil // sort mode may have changed

        // Debounce settings save — no need to hit disk on every toggle.
        settingsSaveTask?.cancel()
        settingsSaveTask = Task {
            try? await Task.sleep(nanoseconds: 500_000_000) // 0.5s debounce
            guard !Task.isCancelled else { return }
            try? storage.saveSettings(newSettings)
        }
    }

    // MARK: - Change Master Password

    func changeMasterPassword(current: String, new: String, hint: String?) -> Bool {
        do {
            try storage.changeMasterPassword(currentPassword: current, newPassword: new, newHint: hint)
            self.masterPassword = new
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: - Cached Computed Properties

    var filteredCredentials: [CredentialEntry] {
        if let cached = cachedFilteredCredentials { return cached }
        let result = computeFilteredCredentials()
        cachedFilteredCredentials = result
        return result
    }

    var allCategories: [String] {
        if let cached = cachedCategories { return cached }
        let cats = Set(credentials.map(\.category)).sorted()
        cachedCategories = cats
        return cats
    }

    var allTags: [String] {
        if let cached = cachedTags { return cached }
        let tags = Set(credentials.flatMap(\.tags)).sorted()
        cachedTags = tags
        return tags
    }

    var passwordHint: String? {
        storage.loadHint()
    }

    var reusedPasswords: Set<String> {
        if let cached = cachedReusedPasswords { return cached }
        var seen: [String: Int] = [:]
        for cred in credentials where !cred.password.isEmpty {
            seen[cred.password, default: 0] += 1
        }
        let result = Set(seen.filter { $0.value > 1 }.keys)
        cachedReusedPasswords = result
        return result
    }

    /// Password health summary for the vault.
    var vaultHealthSummary: VaultHealthSummary {
        let total = credentials.count
        let weak = credentials.filter { PasswordStrength.evaluate($0.password) <= .weak && !$0.password.isEmpty }.count
        let reused = reusedPasswords.count
        let noPassword = credentials.filter(\.password.isEmpty).count
        let old = credentials.filter { cred in
            guard let daysOld = Calendar.current.dateComponents([.day], from: cred.updatedAt, to: Date()).day else { return false }
            return daysOld > 365 && !cred.password.isEmpty
        }.count
        return VaultHealthSummary(total: total, weakPasswords: weak, reusedPasswords: reused, missingPasswords: noPassword, oldPasswords: old)
    }

    // MARK: - Private

    private func invalidateCaches() {
        cachedFilteredCredentials = nil
        cachedCategories = nil
        cachedTags = nil
        cachedReusedPasswords = nil
    }

    private func computeFilteredCredentials() -> [CredentialEntry] {
        var result = credentials

        if showFavoritesOnly {
            result = result.filter(\.isFavorite)
        }

        if let category = selectedCategory, !category.isEmpty {
            if category == "__recent__" {
                result = result.filter { $0.lastUsedAt != nil }
                    .sorted { ($0.lastUsedAt ?? .distantPast) > ($1.lastUsedAt ?? .distantPast) }
                // Apply search filter but skip sort (already sorted by last used)
                if !searchText.isEmpty {
                    let query = searchText.lowercased()
                    result = result.filter {
                        $0.title.lowercased().contains(query) ||
                        $0.username.lowercased().contains(query) ||
                        $0.email.lowercased().contains(query) ||
                        $0.url.lowercased().contains(query) ||
                        $0.tags.contains(where: { $0.lowercased().contains(query) })
                    }
                }
                return result
            }
            result = result.filter { $0.category == category }
        }

        if !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter {
                $0.title.lowercased().contains(query) ||
                $0.username.lowercased().contains(query) ||
                $0.email.lowercased().contains(query) ||
                $0.url.lowercased().contains(query) ||
                $0.notes.lowercased().contains(query) ||
                $0.tags.contains(where: { $0.lowercased().contains(query) })
            }
        }

        switch settings.sortMode {
        case .title:
            result.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        case .dateCreated:
            result.sort { $0.createdAt > $1.createdAt }
        case .dateUpdated:
            result.sort { $0.updatedAt > $1.updatedAt }
        case .category:
            result.sort { $0.category < $1.category }
        }

        return result
    }

    private func saveVault() {
        guard let pw = masterPassword else { return }
        do {
            try storage.saveCredentials(credentials, masterPassword: pw)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func startLockMonitoring() {
        lockManager.updateSettings(settings)
        lockManager.unlock()
        lockManager.startMonitoring { [weak self] in
            Task { @MainActor in
                self?.lockVault()
            }
        }
    }
}

// MARK: - Comparable for PasswordStrength

extension PasswordStrength: Comparable {
    static func < (lhs: PasswordStrength, rhs: PasswordStrength) -> Bool {
        lhs.score < rhs.score
    }
}

// MARK: - Vault Health

struct VaultHealthSummary {
    let total: Int
    let weakPasswords: Int
    let reusedPasswords: Int
    let missingPasswords: Int
    let oldPasswords: Int

    var healthScore: Double {
        guard total > 0 else { return 1.0 }
        let issues = weakPasswords + reusedPasswords + missingPasswords + oldPasswords
        return max(0, 1.0 - (Double(issues) / Double(total)))
    }

    var issueCount: Int {
        weakPasswords + reusedPasswords + missingPasswords + oldPasswords
    }
}
