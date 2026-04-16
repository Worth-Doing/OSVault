import Foundation
import CryptoKit

/// Handles reading and writing the encrypted vault file to disk.
final class VaultStorage {
    private let fileManager = FileManager.default

    var vaultDirectory: URL {
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        return appSupport.appendingPathComponent("OSVault", isDirectory: true)
    }

    var vaultFileURL: URL {
        vaultDirectory.appendingPathComponent("vault.osvault")
    }

    var vaultExists: Bool {
        fileManager.fileExists(atPath: vaultFileURL.path)
    }

    func ensureDirectoryExists() throws {
        if !fileManager.fileExists(atPath: vaultDirectory.path) {
            try fileManager.createDirectory(at: vaultDirectory, withIntermediateDirectories: true)
        }
    }

    func createVault(masterPassword: String, hint: String?) throws {
        let salt = KeyDerivation.generateSalt()

        guard let verificationHash = KeyDerivation.deriveVerificationHash(from: masterPassword, salt: salt) else {
            throw VaultStorageError.keyDerivationFailed
        }

        guard let encryptionKey = KeyDerivation.deriveKey(from: masterPassword, salt: salt) else {
            throw VaultStorageError.keyDerivationFailed
        }

        let metadata = VaultMetadata(
            createdAt: Date(),
            salt: salt,
            kdfIterations: KeyDerivation.iterations,
            verificationHash: verificationHash,
            passwordHint: hint
        )

        let emptyCredentials: [CredentialEntry] = []
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let plaintext = try encoder.encode(emptyCredentials)
        let encrypted = try VaultCrypto.encrypt(plaintext, using: encryptionKey)

        let vaultFile = VaultFile(
            metadata: metadata,
            encryptedPayload: encrypted,
            settings: AppSettings()
        )

        try ensureDirectoryExists()
        let data = try encoder.encode(vaultFile)
        try data.write(to: vaultFileURL, options: [.atomic, .completeFileProtection])
    }

    func verifyPassword(_ password: String) throws -> Bool {
        let vaultFile = try loadVaultFile()
        guard let hash = KeyDerivation.deriveVerificationHash(from: password, salt: vaultFile.metadata.salt) else {
            return false
        }
        return hash == vaultFile.metadata.verificationHash
    }

    func loadCredentials(masterPassword: String) throws -> [CredentialEntry] {
        let vaultFile = try loadVaultFile()

        guard let key = KeyDerivation.deriveKey(from: masterPassword, salt: vaultFile.metadata.salt) else {
            throw VaultStorageError.keyDerivationFailed
        }

        let plaintext = try VaultCrypto.decrypt(vaultFile.encryptedPayload, using: key)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode([CredentialEntry].self, from: plaintext)
    }

    func saveCredentials(_ credentials: [CredentialEntry], masterPassword: String) throws {
        var vaultFile = try loadVaultFile()

        guard let key = KeyDerivation.deriveKey(from: masterPassword, salt: vaultFile.metadata.salt) else {
            throw VaultStorageError.keyDerivationFailed
        }

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let plaintext = try encoder.encode(credentials)
        vaultFile.encryptedPayload = try VaultCrypto.encrypt(plaintext, using: key)

        let data = try encoder.encode(vaultFile)
        try data.write(to: vaultFileURL, options: [.atomic, .completeFileProtection])
    }

    func loadSettings() throws -> AppSettings {
        let vaultFile = try loadVaultFile()
        return vaultFile.settings
    }

    /// Save settings WITHOUT re-encrypting the credential payload.
    /// This is much cheaper than the old approach which decrypted + re-encrypted.
    func saveSettings(_ settings: AppSettings) throws {
        var vaultFile = try loadVaultFile()
        vaultFile.settings = settings

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(vaultFile)
        try data.write(to: vaultFileURL, options: [.atomic, .completeFileProtection])
    }

    func loadHint() -> String? {
        guard let vaultFile = try? loadVaultFile() else { return nil }
        return vaultFile.metadata.passwordHint
    }

    func changeMasterPassword(currentPassword: String, newPassword: String, newHint: String?) throws {
        let credentials = try loadCredentials(masterPassword: currentPassword)
        var vaultFile = try loadVaultFile()

        let newSalt = KeyDerivation.generateSalt()
        guard let newVerificationHash = KeyDerivation.deriveVerificationHash(from: newPassword, salt: newSalt),
              let newKey = KeyDerivation.deriveKey(from: newPassword, salt: newSalt) else {
            throw VaultStorageError.keyDerivationFailed
        }

        vaultFile.metadata.salt = newSalt
        vaultFile.metadata.verificationHash = newVerificationHash
        vaultFile.metadata.kdfIterations = KeyDerivation.iterations
        vaultFile.metadata.passwordHint = newHint

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let plaintext = try encoder.encode(credentials)
        vaultFile.encryptedPayload = try VaultCrypto.encrypt(plaintext, using: newKey)

        let data = try encoder.encode(vaultFile)
        try data.write(to: vaultFileURL, options: [.atomic, .completeFileProtection])
    }

    // MARK: - Export / Import

    /// Export credentials as JSON (already decrypted in memory).
    func exportJSON(credentials: [CredentialEntry]) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(credentials)
    }

    /// Export credentials as CSV.
    func exportCSV(credentials: [CredentialEntry]) -> Data {
        var lines = ["Title,Username,Email,Password,URL,Category,Tags,Notes"]
        for c in credentials {
            let fields = [c.title, c.username, c.email, c.password, c.url, c.category,
                          c.tags.joined(separator: ";"), c.notes]
            let escaped = fields.map { field in
                let f = field.replacingOccurrences(of: "\"", with: "\"\"")
                return "\"\(f)\""
            }
            lines.append(escaped.joined(separator: ","))
        }
        return lines.joined(separator: "\n").data(using: .utf8) ?? Data()
    }

    /// Import credentials from JSON data.
    func importJSON(data: Data) throws -> [CredentialEntry] {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode([CredentialEntry].self, from: data)
    }

    /// Import credentials from CSV data.
    func importCSV(data: Data) throws -> [CredentialEntry] {
        guard let content = String(data: data, encoding: .utf8) else {
            throw VaultStorageError.importFailed
        }

        let rows = parseCSV(content)
        guard rows.count > 1 else { return [] }

        var entries: [CredentialEntry] = []
        for row in rows.dropFirst() { // skip header
            guard row.count >= 4 else { continue }
            let entry = CredentialEntry(
                title: row.count > 0 ? row[0] : "",
                username: row.count > 1 ? row[1] : "",
                email: row.count > 2 ? row[2] : "",
                password: row.count > 3 ? row[3] : "",
                url: row.count > 4 ? row[4] : "",
                notes: row.count > 7 ? row[7] : "",
                tags: row.count > 6 ? row[6].split(separator: ";").map(String.init) : [],
                category: row.count > 5 && !row[5].isEmpty ? row[5] : "General"
            )
            entries.append(entry)
        }
        return entries
    }

    private func parseCSV(_ content: String) -> [[String]] {
        var rows: [[String]] = []
        var currentRow: [String] = []
        var currentField = ""
        var inQuotes = false

        for char in content {
            if inQuotes {
                if char == "\"" {
                    inQuotes = false
                } else {
                    currentField.append(char)
                }
            } else {
                switch char {
                case "\"":
                    inQuotes = true
                case ",":
                    currentRow.append(currentField)
                    currentField = ""
                case "\n", "\r\n":
                    currentRow.append(currentField)
                    currentField = ""
                    if !currentRow.isEmpty {
                        rows.append(currentRow)
                    }
                    currentRow = []
                default:
                    currentField.append(char)
                }
            }
        }

        // Last field/row
        currentRow.append(currentField)
        if !currentRow.isEmpty {
            rows.append(currentRow)
        }
        return rows
    }

    // MARK: - Private

    private func loadVaultFile() throws -> VaultFile {
        guard vaultExists else { throw VaultStorageError.vaultNotFound }
        let data = try Data(contentsOf: vaultFileURL)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(VaultFile.self, from: data)
    }
}

enum VaultStorageError: LocalizedError {
    case vaultNotFound
    case keyDerivationFailed
    case saveFailed
    case importFailed

    var errorDescription: String? {
        switch self {
        case .vaultNotFound: return "No vault found. Please set up your vault first."
        case .keyDerivationFailed: return "Failed to derive encryption key."
        case .saveFailed: return "Failed to save vault data."
        case .importFailed: return "Failed to import data. Check file format."
        }
    }
}
