import SwiftUI

/// A password field with toggle to reveal/hide, plus a copy button.
struct SecureFieldView: View {
    let label: String
    @Binding var text: String
    var isEditable: Bool = true
    var onCopy: (() -> Void)? = nil

    @State private var isRevealed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                if isEditable {
                    if isRevealed {
                        TextField("", text: $text)
                            .textFieldStyle(.plain)
                            .font(.system(.body, design: .monospaced))
                    } else {
                        SecureField("", text: $text)
                            .textFieldStyle(.plain)
                            .font(.system(.body, design: .monospaced))
                    }
                } else {
                    if isRevealed {
                        Text(text)
                            .font(.system(.body, design: .monospaced))
                            .textSelection(.enabled)
                    } else {
                        Text(String(repeating: "•", count: min(text.count, 20)))
                            .font(.system(.body, design: .monospaced))
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                Button {
                    isRevealed.toggle()
                } label: {
                    Image(systemName: isRevealed ? "eye.slash" : "eye")
                        .foregroundStyle(.secondary)
                        .frame(width: 20)
                }
                .buttonStyle(.plain)
                .help(isRevealed ? "Hide" : "Reveal")

                if let onCopy {
                    Button {
                        onCopy()
                    } label: {
                        Image(systemName: "doc.on.doc")
                            .foregroundStyle(.secondary)
                            .frame(width: 20)
                    }
                    .buttonStyle(.plain)
                    .help("Copy")
                }
            }
            .padding(8)
            .background(.quaternary.opacity(0.5))
            .clipShape(RoundedRectangle(cornerRadius: 6))
        }
    }
}
