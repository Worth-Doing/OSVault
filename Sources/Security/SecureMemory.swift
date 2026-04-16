import Foundation

/// Utilities for handling sensitive data in memory.
enum SecureMemory {
    /// Overwrite a Data buffer with zeros before releasing.
    static func wipe(_ data: inout Data) {
        data.withUnsafeMutableBytes { buffer in
            if let baseAddress = buffer.baseAddress {
                memset(baseAddress, 0, buffer.count)
            }
        }
        data = Data()
    }
}
