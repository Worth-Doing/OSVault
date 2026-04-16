<p align="center">
  <img src="Assets/AppIcon.svg" width="128" height="128" alt="OSVault Icon">
</p>

<h1 align="center">OSVault</h1>

<p align="center">
  <strong>Secure, Native macOS Password Vault</strong><br>
  <em>Built with Swift + SwiftUI — No Xcode Required</em>
</p>

<p align="center">
  <a href="https://github.com/Worth-Doing/OSVault/releases/latest"><img src="https://img.shields.io/badge/Download-DMG%20Installer-blue?style=for-the-badge&logo=apple&logoColor=white" alt="Download DMG"></a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-macOS%2014%2B-000000?style=flat-square&logo=apple&logoColor=white" alt="Platform">
  <img src="https://img.shields.io/badge/Swift-5.9+-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift">
  <img src="https://img.shields.io/badge/SwiftUI-5-007AFF?style=flat-square&logo=swift&logoColor=white" alt="SwiftUI">
  <img src="https://img.shields.io/badge/License-MIT-green?style=flat-square" alt="License">
  <img src="https://img.shields.io/badge/Version-2.0.0-blue?style=flat-square" alt="Version">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Encryption-AES--256--GCM-critical?style=flat-square&logo=letsencrypt&logoColor=white" alt="AES-256-GCM">
  <img src="https://img.shields.io/badge/KDF-PBKDF2--SHA256-critical?style=flat-square&logo=letsencrypt&logoColor=white" alt="PBKDF2">
  <img src="https://img.shields.io/badge/KDF%20Iterations-600%2C000-critical?style=flat-square" alt="600K Iterations">
  <img src="https://img.shields.io/badge/Salt-256--bit-critical?style=flat-square" alt="256-bit Salt">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Apple%20Notarized-%E2%9C%93-brightgreen?style=flat-square&logo=apple&logoColor=white" alt="Notarized">
  <img src="https://img.shields.io/badge/Code%20Signed-%E2%9C%93-brightgreen?style=flat-square&logo=apple&logoColor=white" alt="Code Signed">
  <img src="https://img.shields.io/badge/Hardened%20Runtime-%E2%9C%93-brightgreen?style=flat-square&logo=apple&logoColor=white" alt="Hardened Runtime">
  <img src="https://img.shields.io/badge/Gatekeeper-Accepted-brightgreen?style=flat-square&logo=apple&logoColor=white" alt="Gatekeeper">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Architecture-arm64-informational?style=flat-square&logo=apple&logoColor=white" alt="arm64">
  <img src="https://img.shields.io/badge/Build-Swift%20Package%20Manager-F05138?style=flat-square&logo=swift&logoColor=white" alt="SPM">
  <img src="https://img.shields.io/badge/Xcode-Not%20Required-lightgrey?style=flat-square" alt="No Xcode">
  <img src="https://img.shields.io/badge/Storage-Local%20Only-green?style=flat-square" alt="Local Only">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Source%20Files-28-informational?style=flat-square" alt="28 Files">
  <img src="https://img.shields.io/badge/Lines%20of%20Code-3%2C400%2B-informational?style=flat-square" alt="3400+ LOC">
  <img src="https://img.shields.io/badge/Dependencies-Zero-success?style=flat-square" alt="Zero Dependencies">
  <img src="https://img.shields.io/badge/Frameworks-CryptoKit%20%7C%20SwiftUI%20%7C%20AppKit-informational?style=flat-square" alt="Frameworks">
</p>

---

## Screenshots

<p align="center">
  <img src="Assets/screenshots/04-vault-main.png" width="800" alt="Main Vault — Three-column layout with credential detail">
</p>

<p align="center"><em>Main Vault — Sidebar filters, credential list with category icons, and full detail panel</em></p>

<details>
<summary><strong>View all screenshots</strong></summary>

<br>

| Welcome | Create Master Password |
|---------|----------------------|
| ![Welcome](Assets/screenshots/01-welcome.png) | ![Create Password](Assets/screenshots/02-create-password.png) |
| *First-launch onboarding with security feature badges* | *Master password creation with live strength meter* |

| Lock Screen | Password Generator |
|-------------|-------------------|
| ![Locked](Assets/screenshots/03-locked.png) | ![Generator](Assets/screenshots/05-generator.png) |
| *Secure unlock with hint support and shake animation* | *Cryptographic password generator with configurable options* |

| Settings |
|----------|
| ![Settings](Assets/screenshots/06-settings.png) |
| *Security settings — auto-lock, clipboard, master password* |

</details>

---

## Overview

OSVault is a **product-grade, native macOS password vault** that encrypts all your credentials locally on your Mac. No cloud. No subscriptions. No telemetry. Just AES-256-GCM encryption with PBKDF2 key derivation — the same cryptographic standards used by industry-leading security products.

Built entirely in **Swift + SwiftUI** without Xcode as the primary workflow. Signed, notarized, and stapled by Apple — installs and runs on any modern Mac without Gatekeeper warnings.

---

## Download & Install

### [Download OSVault-2.0.0.dmg](https://github.com/Worth-Doing/OSVault/releases/latest)

1. Download the `.dmg` file from the latest release
2. Open the DMG and drag **OSVault** to your **Applications** folder
3. Launch from Applications — no Gatekeeper warnings (Apple Notarized)

> **Requirements:** macOS 14.0 (Sonoma) or later, Apple Silicon (arm64)

---

## Features

### Security First

| Feature | Detail |
|---------|--------|
| **Encryption** | AES-256-GCM authenticated encryption |
| **Key Derivation** | PBKDF2-SHA256 with 600,000 iterations |
| **Salt** | 256-bit cryptographically random per vault |
| **Verification** | Secondary hash derivation — master password never stored |
| **File Protection** | Atomic writes with macOS `completeFileProtection` |
| **Clipboard Security** | Auto-clear after configurable timeout (default 30s) |
| **Auto-Lock** | On inactivity, system sleep, and app background |
| **Password Generator** | Rejection sampling — zero modulo bias |
| **Memory** | Master password cleared from memory on lock |

### Credential Management

- Store credentials for websites and apps with full metadata
- Fields: **Title**, **Username**, **Email**, **Password**, **URL**, **Notes**, **Tags**, **Category**
- **15 built-in categories** with SF Symbol icons and color coding
- **Favorites** and **Recently Used** quick-access filters
- **Instant search** across all fields (title, username, email, URL, notes, tags)
- **Sort** by title, date created, date updated, or category
- **Duplicate** entries with one click
- **Context menus** — right-click to copy username/email/password, open URL, favorite, delete

### Password Generator

- Configurable length (8–64 characters)
- Toggle: uppercase, lowercase, numbers, symbols
- Exclude ambiguous characters (0, O, l, 1, I)
- **Cryptographically unbiased** — uses rejection sampling with `SecRandomCopyBytes`
- Live strength preview with segmented strength meter
- One-click copy or use in credential form

### Vault Health Audit

- Real-time **security health score** (percentage-based)
- Detects **weak passwords** across your vault
- Detects **reused passwords** across services
- Flags **missing passwords** and **passwords older than 1 year**
- Visual breakdown in sidebar popover

### Import & Export

- **Export as JSON** — full credential data, pretty-printed
- **Export as CSV** — compatible with other password managers
- **Import from JSON** — restore from backup
- **Import from CSV** — migrate from other tools (1Password, Bitwarden, Chrome, etc.)

### macOS Native Experience

- Three-column `NavigationSplitView` layout (sidebar / list / detail)
- Native macOS Settings window with tabbed interface
- **Keyboard shortcuts**: `⌘N` new credential, `⌘L` lock, `⌘⇧G` generator, `⌘F` search, `⌘,` settings
- Spring-based animations throughout
- Context menus on credential rows
- Translucent vibrancy backgrounds on lock/onboarding screens
- Native `NSSavePanel` / `NSOpenPanel` for export/import
- SF Symbols iconography throughout

---

## Security Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Master Password                       │
│                    (user input)                           │
└───────────────────────┬─────────────────────────────────┘
                        │
                ┌───────▼────────┐
                │  PBKDF2-SHA256 │
                │  600K iter     │
                │  + 256-bit     │
                │    random salt │
                └───────┬────────┘
                        │
            ┌───────────┼───────────┐
            ▼                       ▼
  ┌──────────────────┐   ┌──────────────────┐
  │  256-bit AES Key │   │ Verification Hash│
  │  (encrypt/       │   │ (password check, │
  │   decrypt vault) │   │  never stored    │
  └────────┬─────────┘   │  as key)         │
           │              └──────────────────┘
           ▼
  ┌──────────────────┐
  │   AES-256-GCM    │
  │  + random nonce  │
  │  + auth tag      │
  └────────┬─────────┘
           │
           ▼
  ┌──────────────────────────────────────────┐
  │              vault.osvault               │
  │  ┌─────────────────────────────────────┐ │
  │  │ Metadata (unencrypted)              │ │
  │  │  - salt, KDF params, version        │ │
  │  │  - verification hash, hint          │ │
  │  ├─────────────────────────────────────┤ │
  │  │ Encrypted Payload (AES-256-GCM)     │ │
  │  │  - ciphertext + nonce + auth tag    │ │
  │  │  - contains all credentials as JSON │ │
  │  ├─────────────────────────────────────┤ │
  │  │ Settings (unencrypted, no secrets)  │ │
  │  │  - timeouts, sort mode, prefs       │ │
  │  └─────────────────────────────────────┘ │
  └──────────────────────────────────────────┘
```

### What is encrypted

- All credential passwords, usernames, emails, URLs, notes, tags

### What is NOT encrypted

- Vault metadata (salt, KDF parameters, version) — required to derive the key
- App settings (timeouts, sort mode) — contains no sensitive data

### What is NEVER stored

- Master password (only held in memory while unlocked, cleared on lock)
- Derived encryption key (recomputed from password each session)

---

## Project Structure

```
Sources/
├── App/
│   └── OSVaultApp.swift              App entry, window, commands, import handler
├── Core/
│   └── AppState.swift                Central state (vault lifecycle, CRUD, caching, health)
├── Security/
│   ├── KeyDerivation.swift           PBKDF2-SHA256, 600K iterations, 256-bit salt
│   ├── VaultCrypto.swift             AES-256-GCM encrypt/decrypt
│   └── SecureMemory.swift            Memory wipe utilities
├── Models/
│   ├── CredentialEntry.swift         Credential data model (13 fields)
│   ├── VaultMetadata.swift           KDF params, verification hash, version
│   ├── VaultFile.swift               On-disk format wrapper
│   └── AppSettings.swift             User preferences
├── Storage/
│   └── VaultStorage.swift            Encrypted vault I/O, JSON/CSV export/import
├── Services/
│   ├── PasswordGenerator.swift       Unbiased cryptographic generation + strength eval
│   ├── ClipboardManager.swift        Copy with timed auto-clear
│   └── LockManager.swift             Auto-lock (inactivity, sleep, background)
├── Features/
│   ├── Onboarding/OnboardingView.swift
│   ├── Auth/UnlockView.swift
│   ├── Vault/
│   │   ├── MainVaultView.swift       Three-column NavigationSplitView
│   │   ├── SidebarView.swift         Filters + vault health
│   │   ├── CredentialListView.swift  Searchable list + context menus + export
│   │   ├── CredentialDetailView.swift Read-only detail + copy actions
│   │   ├── CredentialEditorView.swift Add/edit form + generator integration
│   │   └── VaultHealthView.swift     Security audit popover
│   ├── Generator/PasswordGeneratorView.swift
│   └── Settings/SettingsView.swift   Security, General, Data, About tabs
└── UI/Components/
    ├── SecureFieldView.swift         Password reveal/copy
    ├── StrengthMeter.swift           Visual bar + segmented dots
    ├── CopiedToast.swift             Toast notification
    ├── CategoryIcon.swift            SF Symbol mapping (15 categories)
    └── VisualEffectBackground.swift  macOS vibrancy
```

---

## Build from Source

```bash
# Clone
git clone https://github.com/Worth-Doing/OSVault.git
cd OSVault

# Debug build
swift build

# Release build
swift build -c release

# Run
.build/release/OSVault
```

> **No Xcode required.** Only the Swift toolchain (included with Xcode Command Line Tools).

---

## Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| `⌘N` | New credential |
| `⌘F` | Focus search |
| `⌘L` | Lock vault |
| `⌘⇧G` | Password generator |
| `⌘,` | Settings |
| `⌘⏎` | Save/confirm |
| `Esc` | Cancel/close |
| Right-click | Context menu on credential |

---

## Vault File Location

```
~/Library/Application Support/OSVault/vault.osvault
```

---

## Tech Stack

| Component | Technology |
|-----------|------------|
| Language | Swift 5.9+ |
| UI Framework | SwiftUI 5 |
| Encryption | Apple CryptoKit (AES-256-GCM) |
| Key Derivation | CommonCrypto (PBKDF2-SHA256) |
| Random | Security framework (SecRandomCopyBytes) |
| Clipboard | AppKit (NSPasteboard) |
| File I/O | Foundation (Codable + JSON) |
| Build System | Swift Package Manager |
| Signing | Developer ID Application |
| Notarization | Apple notarytool |

---

## Metrics

| Metric | Value |
|--------|-------|
| Source files | 28 |
| Lines of code | 3,400+ |
| External dependencies | 0 |
| KDF iterations | 600,000 |
| Salt size | 256 bits |
| Key size | 256 bits |
| Nonce size | 96 bits |
| Auth tag size | 128 bits |
| Min password length | 8 characters |
| Categories | 15 built-in |
| DMG size | ~2.2 MB |
| Binary size | ~1.8 MB |
| Build time (release) | ~5 seconds |

---

## Roadmap

- [ ] Touch ID / biometric unlock
- [ ] TOTP / 2FA secret storage
- [ ] Password history per credential
- [ ] Multiple vaults
- [ ] Encrypted export (password-protected archive)
- [ ] HIBP breach detection integration
- [ ] Safari / browser extension
- [ ] Menu bar quick access
- [ ] Custom fields per credential

---

## License

MIT License — see [LICENSE](LICENSE) for details.

---

<p align="center">
  <img src="https://img.shields.io/badge/Built%20with-Claude%20Code-blueviolet?style=for-the-badge&logo=anthropic&logoColor=white" alt="Built with Claude Code">
  <img src="https://img.shields.io/badge/By-WorthDoing%20AI-black?style=for-the-badge" alt="WorthDoing AI">
</p>

<p align="center">
  <sub>All data stays on your Mac. No cloud. No tracking. No subscriptions.</sub>
</p>
