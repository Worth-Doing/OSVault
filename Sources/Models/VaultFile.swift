import Foundation

/// The on-disk vault file format: metadata (unencrypted) + encrypted credential payload.
struct VaultFile: Codable {
    /// Unencrypted metadata for KDF parameters, verification, and version.
    var metadata: VaultMetadata

    /// Encrypted payload containing all credential entries.
    var encryptedPayload: VaultCrypto.EncryptedPayload

    /// App settings (stored unencrypted — no sensitive data).
    var settings: AppSettings
}
