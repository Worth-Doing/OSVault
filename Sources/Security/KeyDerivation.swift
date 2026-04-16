import Foundation
import CryptoKit
import CommonCrypto

/// Key derivation using PBKDF2-SHA256 with high iteration count.
/// Derives a 256-bit key from the master password + salt.
enum KeyDerivation {
    /// Number of PBKDF2 iterations — high enough to resist brute force.
    static let iterations: UInt32 = 600_000

    /// Salt length in bytes.
    static let saltLength = 32

    /// Derived key length in bytes (256-bit for AES-256).
    static let keyLength = 32

    /// Generate a cryptographically secure random salt.
    static func generateSalt() -> Data {
        var salt = Data(count: saltLength)
        salt.withUnsafeMutableBytes { buffer in
            _ = SecRandomCopyBytes(kSecRandomDefault, saltLength, buffer.baseAddress!)
        }
        return salt
    }

    /// Derive a 256-bit symmetric key from master password and salt using PBKDF2-SHA256.
    static func deriveKey(from password: String, salt: Data) -> SymmetricKey? {
        guard let passwordData = password.data(using: .utf8) else { return nil }

        var derivedKey = Data(count: keyLength)
        let status = derivedKey.withUnsafeMutableBytes { derivedBytes in
            passwordData.withUnsafeBytes { passwordBytes in
                salt.withUnsafeBytes { saltBytes in
                    CCKeyDerivationPBKDF(
                        CCPBKDFAlgorithm(kCCPBKDF2),
                        passwordBytes.baseAddress?.assumingMemoryBound(to: Int8.self),
                        passwordData.count,
                        saltBytes.baseAddress?.assumingMemoryBound(to: UInt8.self),
                        salt.count,
                        CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256),
                        iterations,
                        derivedBytes.baseAddress?.assumingMemoryBound(to: UInt8.self),
                        keyLength
                    )
                }
            }
        }

        guard status == kCCSuccess else { return nil }
        return SymmetricKey(data: derivedKey)
    }

    /// Derive a verification hash — a secondary derivation used to verify the master password
    /// without storing the key itself. Uses a different "purpose" salt appended to the main salt.
    static func deriveVerificationHash(from password: String, salt: Data) -> Data? {
        let purposeSalt = salt + Data("OSVault.verify".utf8)
        guard let key = deriveKey(from: password, salt: purposeSalt) else { return nil }
        return key.withUnsafeBytes { Data($0) }
    }
}
