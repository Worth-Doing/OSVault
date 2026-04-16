import AppKit
import Foundation

/// Manages clipboard operations with timed auto-clear for security.
@MainActor
final class ClipboardManager: ObservableObject {
    @Published var showCopiedFeedback = false
    @Published var copiedFieldName = ""

    private var clearTask: Task<Void, Never>?

    /// Copy a value to the clipboard and schedule auto-clear.
    func copy(_ value: String, fieldName: String, clearAfter: TimeInterval) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(value, forType: .string)

        copiedFieldName = fieldName
        showCopiedFeedback = true

        clearTask?.cancel()

        if clearAfter > 0 {
            clearTask = Task {
                try? await Task.sleep(nanoseconds: UInt64(clearAfter * 1_000_000_000))
                if !Task.isCancelled {
                    self.clearClipboard()
                }
            }
        }

        // Auto-hide feedback after 2 seconds.
        Task {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            if !Task.isCancelled {
                self.showCopiedFeedback = false
            }
        }
    }

    /// Clear the system clipboard.
    func clearClipboard() {
        NSPasteboard.general.clearContents()
    }
}
