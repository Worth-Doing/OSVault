import Foundation
import CryptoKit

/// AES-256-GCM authenticated encryption for vault data.
enum VaultCrypto {

    struct EncryptedPayload: Codable {
        let ciphertext: Data
        let nonce: Data
        let tag: Data
    }

    /// Encrypt data using AES-256-GCM with the provided symmetric key.
    /// Returns the encrypted payload containing ciphertext, nonce, and authentication tag.
    static func encrypt(_ plaintext: Data, using key: SymmetricKey) throws -> EncryptedPayload {
        let nonce = AES.GCM.Nonce()
        let sealed = try AES.GCM.seal(plaintext, using: key, nonce: nonce)

        guard let combined = sealed.combined else {
            throw VaultCryptoError.encryptionFailed
        }

        // AES-GCM combined format: nonce (12) + ciphertext + tag (16)
        let nonceData = Data(nonce)
        let ciphertext = combined.dropFirst(12).dropLast(16)
        let tag = combined.suffix(16)

        return EncryptedPayload(
            ciphertext: Data(ciphertext),
            nonce: nonceData,
            tag: Data(tag)
        )
    }

    /// Decrypt an encrypted payload using AES-256-GCM with the provided symmetric key.
    /// Verifies the authentication tag to detect tampering.
    static func decrypt(_ payload: EncryptedPayload, using key: SymmetricKey) throws -> Data {
        let nonce = try AES.GCM.Nonce(data: payload.nonce)
        let sealedBox = try AES.GCM.SealedBox(
            nonce: nonce,
            ciphertext: payload.ciphertext,
            tag: payload.tag
        )
        return try AES.GCM.open(sealedBox, using: key)
    }
}

enum VaultCryptoError: LocalizedError {
    case encryptionFailed
    case decryptionFailed
    case corruptedData

    var errorDescription: String? {
        switch self {
        case .encryptionFailed: return "Failed to encrypt vault data."
        case .decryptionFailed: return "Failed to decrypt vault data. The master password may be incorrect."
        case .corruptedData: return "Vault data appears to be corrupted or tampered with."
        }
    }
}
