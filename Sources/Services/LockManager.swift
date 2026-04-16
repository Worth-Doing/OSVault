import Foundation
import Combine
import AppKit

/// Manages vault lock state: auto-lock on inactivity, background, and sleep.
@MainActor
final class LockManager: ObservableObject {
    @Published var isLocked = true

    private var inactivityTimer: Timer?
    private var settings: AppSettings
    private var onLock: (() -> Void)?
    private var sleepObserver: NSObjectProtocol?
    private var resignObserver: NSObjectProtocol?

    init(settings: AppSettings = AppSettings()) {
        self.settings = settings
    }

    /// Start monitoring for lock conditions.
    func startMonitoring(onLock: @escaping () -> Void) {
        self.onLock = onLock
        resetInactivityTimer()
        observeSystemEvents()
    }

    /// Stop all monitoring.
    func stopMonitoring() {
        inactivityTimer?.invalidate()
        inactivityTimer = nil

        if let observer = sleepObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(observer)
        }
        if let observer = resignObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    /// Call on any user interaction to reset the inactivity timer.
    func recordActivity() {
        resetInactivityTimer()
    }

    /// Lock the vault immediately.
    func lock() {
        isLocked = true
        inactivityTimer?.invalidate()
        onLock?()
    }

    /// Unlock the vault.
    func unlock() {
        isLocked = false
        resetInactivityTimer()
    }

    /// Update settings and restart timers.
    func updateSettings(_ newSettings: AppSettings) {
        self.settings = newSettings
        if !isLocked {
            resetInactivityTimer()
        }
    }

    // MARK: - Private

    private func resetInactivityTimer() {
        inactivityTimer?.invalidate()
        let timeout = settings.autoLockTimeout
        guard timeout > 0 else { return }

        inactivityTimer = Timer.scheduledTimer(withTimeInterval: timeout, repeats: false) { [weak self] _ in
            Task { @MainActor in
                self?.lock()
            }
        }
    }

    private func observeSystemEvents() {
        // Lock on system sleep.
        if settings.lockOnSleep {
            sleepObserver = NSWorkspace.shared.notificationCenter.addObserver(
                forName: NSWorkspace.willSleepNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor in
                    if self?.isLocked == false {
                        self?.lock()
                    }
                }
            }
        }

        // Lock when app resigns active.
        if settings.lockOnBackground {
            resignObserver = NotificationCenter.default.addObserver(
                forName: NSApplication.didResignActiveNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor in
                    if self?.isLocked == false {
                        self?.lock()
                    }
                }
            }
        }
    }
}
