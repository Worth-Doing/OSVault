import Foundation

/// User-configurable application settings.
struct AppSettings: Codable {
    /// Auto-lock timeout in seconds. 0 means never auto-lock.
    var autoLockTimeout: TimeInterval = 300 // 5 minutes

    /// Clipboard clear timeout in seconds. 0 means never clear.
    var clipboardClearTimeout: TimeInterval = 30

    /// Lock when the app goes to background.
    var lockOnBackground: Bool = true

    /// Lock on system sleep.
    var lockOnSleep: Bool = true

    /// Default sort mode for credential list.
    var sortMode: SortMode = .title

    /// Whether to show password strength warnings.
    var showStrengthWarnings: Bool = true

    enum SortMode: String, Codable, CaseIterable {
        case title = "Title"
        case dateCreated = "Date Created"
        case dateUpdated = "Date Updated"
        case category = "Category"
    }
}
