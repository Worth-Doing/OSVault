import SwiftUI

struct UnlockView: View {
    @EnvironmentObject var appState: AppState

    @State private var password = ""
    @State private var errorText = ""
    @State private var isUnlocking = false
    @State private var showHint = false
    @State private var failedAttempts = 0
    @State private var shakeOffset: CGFloat = 0
    @State private var lockIconRotation: Double = 0

    var body: some View {
        ZStack {
            VisualEffectBackground()

            VStack(spacing: 28) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(.secondary.opacity(0.06))
                        .frame(width: 120, height: 120)
                    Image(systemName: "lock.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(.secondary)
                        .symbolEffect(.bounce, value: failedAttempts)
                        .rotationEffect(.degrees(lockIconRotation))
                }

                VStack(spacing: 8) {
                    Text("OSVault is Locked")
                        .font(.system(size: 28, weight: .bold, design: .rounded))

                    Text("Enter your master password to unlock.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                VStack(spacing: 14) {
                    SecureField("Master Password", text: $password)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 320)
                        .offset(x: shakeOffset)
                        .onSubmit { unlock() }

                    if !errorText.isEmpty {
                        Label(errorText, systemImage: "xmark.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.red)
                            .transition(.opacity.combined(with: .scale(scale: 0.9)))
                    }

                    if showHint, let hint = appState.passwordHint {
                        HStack(spacing: 6) {
                            Image(systemName: "lightbulb.fill")
                                .font(.caption)
                                .foregroundStyle(.yellow)
                            Text("Hint: \(hint)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.yellow.opacity(0.08))
                        .clipShape(Capsule())
                        .transition(.opacity.combined(with: .scale(scale: 0.9)))
                    }
                }

                Button {
                    unlock()
                } label: {
                    if isUnlocking {
                        ProgressView()
                            .controlSize(.small)
                            .frame(width: 220)
                            .padding(.vertical, 11)
                    } else {
                        Text("Unlock")
                            .font(.headline)
                            .frame(width: 220)
                            .padding(.vertical, 11)
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(password.isEmpty || isUnlocking)
                .keyboardShortcut(.return, modifiers: [])

                if appState.passwordHint != nil && !showHint {
                    Button("Show Hint") {
                        withAnimation(.spring(response: 0.3)) { showHint = true }
                    }
                    .buttonStyle(.plain)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                Spacer()
            }
            .frame(width: 480)
            .padding(48)
        }
        .frame(minWidth: 640, minHeight: 560)
    }

    private func unlock() {
        errorText = ""
        isUnlocking = true

        Task.detached {
            let success = await MainActor.run {
                appState.unlock(masterPassword: password)
            }
            await MainActor.run {
                isUnlocking = false
                if success {
                    withAnimation(.spring(response: 0.3)) {
                        lockIconRotation = -15
                    }
                } else {
                    failedAttempts += 1
                    withAnimation(.spring(response: 0.3)) {
                        errorText = "Incorrect password. Please try again."
                    }
                    password = ""
                    performShake()
                    if failedAttempts >= 3 {
                        withAnimation(.spring(response: 0.3)) { showHint = true }
                    }
                }
            }
        }
    }

    private func performShake() {
        let animation = Animation.spring(response: 0.08, dampingFraction: 0.3)
        withAnimation(animation) { shakeOffset = -12 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            withAnimation(animation) { shakeOffset = 12 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            withAnimation(animation) { shakeOffset = -8 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) {
            withAnimation(.spring(response: 0.12, dampingFraction: 0.6)) { shakeOffset = 0 }
        }
    }
}
