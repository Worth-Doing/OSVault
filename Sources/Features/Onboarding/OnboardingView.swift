import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState

    @State private var masterPassword = ""
    @State private var confirmPassword = ""
    @State private var hint = ""
    @State private var step: OnboardingStep = .welcome
    @State private var errorText = ""
    @State private var isCreating = false

    enum OnboardingStep {
        case welcome
        case createPassword
    }

    var body: some View {
        ZStack {
            VisualEffectBackground()

            VStack(spacing: 0) {
                switch step {
                case .welcome:
                    welcomeView
                        .transition(.asymmetric(
                            insertion: .move(edge: .leading).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                case .createPassword:
                    createPasswordView
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .trailing).combined(with: .opacity)
                        ))
                }
            }
            .frame(width: 480)
            .padding(48)
        }
        .frame(minWidth: 640, minHeight: 560)
    }

    // MARK: - Welcome

    private var welcomeView: some View {
        VStack(spacing: 28) {
            Spacer()

            ZStack {
                Circle()
                    .fill(.blue.opacity(0.08))
                    .frame(width: 120, height: 120)
                Circle()
                    .fill(.blue.opacity(0.05))
                    .frame(width: 160, height: 160)
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 52))
                    .foregroundStyle(.blue.gradient)
                    .symbolEffect(.pulse, options: .repeating)
            }

            VStack(spacing: 10) {
                Text("Welcome to OSVault")
                    .font(.system(size: 30, weight: .bold, design: .rounded))

                Text("Your secure, private password vault.\nAll data stays encrypted on your Mac.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
            }

            VStack(spacing: 8) {
                featureBadge(icon: "lock.fill", text: "AES-256-GCM encryption")
                featureBadge(icon: "key.fill", text: "PBKDF2 key derivation with 600K iterations")
                featureBadge(icon: "externaldrive.fill", text: "Everything stored locally on your Mac")
            }
            .padding(.top, 4)

            Spacer()

            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    step = .createPassword
                }
            } label: {
                Text("Get Started")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
    }

    private func featureBadge(icon: String, text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(.blue)
                .frame(width: 20)
            Text(text)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.quaternary.opacity(0.4))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    // MARK: - Create Password

    private var createPasswordView: some View {
        VStack(spacing: 24) {
            Spacer()

            ZStack {
                Circle()
                    .fill(.blue.opacity(0.08))
                    .frame(width: 96, height: 96)
                Image(systemName: "key.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(.blue.gradient)
            }

            VStack(spacing: 8) {
                Text("Create Master Password")
                    .font(.system(size: 26, weight: .bold, design: .rounded))

                Text("This password encrypts your vault.\nIt cannot be recovered if lost.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
            }

            VStack(spacing: 14) {
                FormField(label: "Master Password") {
                    SecureField("Enter master password", text: $masterPassword)
                        .textFieldStyle(.roundedBorder)
                }

                if !masterPassword.isEmpty {
                    StrengthMeter(strength: PasswordStrength.evaluate(masterPassword))
                        .padding(.horizontal, 2)
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                }

                FormField(label: "Confirm Password") {
                    SecureField("Confirm master password", text: $confirmPassword)
                        .textFieldStyle(.roundedBorder)
                }

                FormField(label: "Password Hint (optional)") {
                    TextField("A hint to help you remember", text: $hint)
                        .textFieldStyle(.roundedBorder)
                }

                if !errorText.isEmpty {
                    Label(errorText, systemImage: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundStyle(.red)
                        .transition(.opacity)
                }
            }
            .padding(.top, 4)

            Spacer()

            HStack(spacing: 12) {
                Button("Back") {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                        step = .welcome
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.large)

                Button {
                    createVault()
                } label: {
                    if isCreating {
                        ProgressView()
                            .controlSize(.small)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                    } else {
                        Text("Create Vault")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(isCreating || masterPassword.isEmpty)
            }
        }
    }

    // MARK: - Actions

    private func createVault() {
        errorText = ""

        guard masterPassword.count >= 8 else {
            withAnimation { errorText = "Password must be at least 8 characters." }
            return
        }
        guard masterPassword == confirmPassword else {
            withAnimation { errorText = "Passwords do not match." }
            return
        }

        guard PasswordStrength.meetsMinimumForMaster(masterPassword) else {
            withAnimation { errorText = "Please choose a stronger password." }
            return
        }

        isCreating = true
        Task.detached {
            await MainActor.run {
                appState.createVault(
                    masterPassword: masterPassword,
                    hint: hint.isEmpty ? nil : hint
                )
                isCreating = false
                masterPassword = ""
                confirmPassword = ""
            }
        }
    }
}

/// Reusable form field label wrapper.
struct FormField<Content: View>: View {
    let label: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)
            content
        }
    }
}
