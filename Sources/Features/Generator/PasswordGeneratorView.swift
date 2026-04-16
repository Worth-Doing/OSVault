import SwiftUI

struct PasswordGeneratorView: View {
    var onUse: ((String) -> Void)? = nil

    @Environment(\.dismiss) var dismiss
    @State private var options = PasswordGeneratorOptions()
    @State private var generatedPassword = ""
    @State private var copied = false
    @State private var regenerateCount = 0

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Label("Password Generator", systemImage: "wand.and.stars")
                    .font(.headline)
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.tertiary)
                        .font(.title3)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)

            Divider()

            VStack(spacing: 20) {
                // Password preview
                VStack(spacing: 10) {
                    Text(generatedPassword.isEmpty ? "Click Generate" : generatedPassword)
                        .font(.system(size: 15, design: .monospaced))
                        .textSelection(.enabled)
                        .padding(14)
                        .frame(maxWidth: .infinity)
                        .background(.quaternary.opacity(0.4))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .contentTransition(.numericText())
                        .animation(.default, value: regenerateCount)

                    if !generatedPassword.isEmpty {
                        StrengthMeter(strength: PasswordStrength.evaluate(generatedPassword))
                    }
                }

                // Length slider
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Length")
                            .font(.callout)
                            .fontWeight(.medium)
                        Spacer()
                        Text("\(options.length)")
                            .font(.system(.callout, design: .monospaced))
                            .fontWeight(.semibold)
                            .foregroundStyle(.blue)
                            .frame(width: 30, alignment: .trailing)
                    }
                    Slider(value: Binding(
                        get: { Double(options.length) },
                        set: { options.length = Int($0) }
                    ), in: 8...64, step: 1)
                    .tint(.blue)
                }

                Divider()

                // Character options
                VStack(alignment: .leading, spacing: 10) {
                    Text("Character Types")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)

                    Toggle("Uppercase Letters (A-Z)", isOn: $options.includeUppercase)
                    Toggle("Lowercase Letters (a-z)", isOn: $options.includeLowercase)
                    Toggle("Numbers (0-9)", isOn: $options.includeNumbers)
                    Toggle("Symbols (!@#$...)", isOn: $options.includeSymbols)

                    Divider()

                    Toggle("Exclude Ambiguous (0, O, l, 1, I)", isOn: $options.excludeAmbiguous)
                }
                .toggleStyle(.switch)
                .controlSize(.small)

                Spacer()
            }
            .padding(20)

            Divider()

            // Actions
            HStack(spacing: 12) {
                Button {
                    regenerate()
                } label: {
                    Label("Generate", systemImage: "arrow.clockwise")
                }
                .buttonStyle(.bordered)
                .keyboardShortcut("g", modifiers: .command)

                Button {
                    copyPassword()
                } label: {
                    Label(copied ? "Copied!" : "Copy", systemImage: copied ? "checkmark" : "doc.on.doc")
                }
                .buttonStyle(.bordered)
                .disabled(generatedPassword.isEmpty)

                Spacer()

                if let onUse {
                    Button("Use Password") {
                        onUse(generatedPassword)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(generatedPassword.isEmpty)
                    .keyboardShortcut(.return, modifiers: .command)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
        }
        .frame(width: 440, height: 560)
        .onAppear { regenerate() }
    }

    private func regenerate() {
        generatedPassword = PasswordGenerator.generate(with: options)
        regenerateCount += 1
        copied = false
    }

    private func copyPassword() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(generatedPassword, forType: .string)
        copied = true
        Task {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            copied = false
        }
    }
}
