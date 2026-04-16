import Foundation

/// Metadata stored alongside the vault — never encrypted, used for KDF parameters and verification.
struct VaultMetadata: Codable {
    /// File format version for migration support.
    var version: Int = 1

    /// When the vault was first created.
    var createdAt: Date

    /// Salt used for key derivation (stored as base64).
    var salt: Data

    /// PBKDF2 iteration count used during creation.
    var kdfIterations: UInt32

    /// Hash used to verify the master password without storing it.
    var verificationHash: Data

    /// Optional user-defined hint for the master password.
    var passwordHint: String?

    /// Encryption scheme identifier for future-proofing.
    var encryptionScheme: String = "AES-256-GCM"

    /// KDF algorithm identifier.
    var kdfAlgorithm: String = "PBKDF2-SHA256"
}
