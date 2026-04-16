import SwiftUI

struct CredentialDetailView: View {
    let credential: CredentialEntry
    @EnvironmentObject var appState: AppState
    @State private var showEditSheet = false
    @State private var showDeleteAlert = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Header card
                headerSection
                    .padding(24)

                Divider().padding(.horizontal, 24)

                // Fields
                VStack(alignment: .leading, spacing: 16) {
                    fieldsSection
                    tagsSection
                    notesSection
                }
                .padding(24)

                Divider().padding(.horizontal, 24)

                // Metadata & strength
                VStack(alignment: .leading, spacing: 16) {
                    metadataSection

                    if !credential.password.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("PASSWORD STRENGTH")
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .foregroundStyle(.tertiary)
                                .tracking(0.5)
                            StrengthMeter(strength: PasswordStrength.evaluate(credential.password))
                        }
                    }
                }
                .padding(24)
            }
        }
        .frame(minWidth: 320)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button {
                    showEditSheet = true
                } label: {
                    Image(systemName: "pencil")
                }
                .help("Edit (⌘E)")

                Menu {
                    Button {
                        appState.duplicateCredential(credential)
                    } label: {
                        Label("Duplicate", systemImage: "doc.on.doc")
                    }

                    if !credential.url.isEmpty {
                        Button {
                            if let url = URL(string: credential.url) {
                                NSWorkspace.shared.open(url)
                            }
                        } label: {
                            Label("Open URL", systemImage: "arrow.up.right.square")
                        }
                    }

                    Divider()

                    Button(role: .destructive) {
                        showDeleteAlert = true
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            CredentialEditorView(mode: .edit(credential))
                .environmentObject(appState)
        }
        .alert("Delete Credential?", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                appState.deleteCredential(credential)
            }
        } message: {
            Text("This will permanently delete \"\(credential.title)\". This action cannot be undone.")
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack(spacing: 14) {
            CategoryIcon(category: credential.category, size: 26)
                .frame(width: 50, height: 50)
                .background(.quaternary.opacity(0.5))
                .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 4) {
                Text(credential.title.isEmpty ? "Untitled" : credential.title)
                    .font(.system(size: 20, weight: .semibold))

                HStack(spacing: 6) {
                    Text(credential.category)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(.quaternary)
                        .clipShape(Capsule())

                    if isReused {
                        Label("Reused", systemImage: "exclamationmark.triangle.fill")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundStyle(.orange)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(.orange.opacity(0.1))
                            .clipShape(Capsule())
                    }
                }
            }

            Spacer()

            Button {
                appState.toggleFavorite(credential)
            } label: {
                Image(systemName: credential.isFavorite ? "star.fill" : "star")
                    .foregroundStyle(credential.isFavorite ? .yellow : .secondary)
                    .font(.title3)
            }
            .buttonStyle(.plain)
            .help(credential.isFavorite ? "Remove from favorites" : "Add to favorites")
            .accessibilityLabel(credential.isFavorite ? "Remove from favorites" : "Add to favorites")
        }
    }

    // MARK: - Fields

    @ViewBuilder
    private var fieldsSection: some View {
        if !credential.username.isEmpty {
            DetailFieldRow(label: "USERNAME", value: credential.username, icon: "person.fill") {
                copyField(credential.username, name: "Username")
            }
        }

        if !credential.email.isEmpty {
            DetailFieldRow(label: "EMAIL", value: credential.email, icon: "envelope.fill") {
                copyField(credential.email, name: "Email")
            }
        }

        // Password
        VStack(alignment: .leading, spacing: 5) {
            Text("PASSWORD")
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundStyle(.tertiary)
                .tracking(0.5)
            SecureFieldView(
                label: "",
                text: .constant(credential.password),
                isEditable: false,
                onCopy: {
                    copyField(credential.password, name: "Password")
                    appState.markUsed(credential)
                }
            )
        }

        if !credential.url.isEmpty {
            VStack(alignment: .leading, spacing: 5) {
                Text("URL")
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.tertiary)
                    .tracking(0.5)
                HStack {
                    Image(systemName: "link")
                        .foregroundStyle(.tertiary)
                        .frame(width: 16)
                    Text(credential.url)
                        .font(.callout)
                        .foregroundStyle(.blue)
                        .textSelection(.enabled)
                        .lineLimit(1)
                    Spacer()
                    Button {
                        if let url = URL(string: credential.url) {
                            NSWorkspace.shared.open(url)
                        }
                    } label: {
                        Image(systemName: "arrow.up.right.square")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .help("Open in Browser")

                    Button {
                        copyField(credential.url, name: "URL")
                    } label: {
                        Image(systemName: "doc.on.doc")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .help("Copy URL")
                }
                .padding(8)
                .background(.quaternary.opacity(0.3))
                .clipShape(RoundedRectangle(cornerRadius: 6))
            }
        }
    }

    // MARK: - Tags

    @ViewBuilder
    private var tagsSection: some View {
        if !credential.tags.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text("TAGS")
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.tertiary)
                    .tracking(0.5)
                FlowLayout(spacing: 6) {
                    ForEach(credential.tags, id: \.self) { tag in
                        Text(tag)
                            .font(.caption2)
                            .fontWeight(.medium)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(.blue.opacity(0.1))
                            .foregroundStyle(.blue)
                            .clipShape(Capsule())
                    }
                }
            }
        }
    }

    // MARK: - Notes

    @ViewBuilder
    private var notesSection: some View {
        if !credential.notes.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text("NOTES")
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.tertiary)
                    .tracking(0.5)
                Text(credential.notes)
                    .font(.callout)
                    .textSelection(.enabled)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.quaternary.opacity(0.25))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    // MARK: - Metadata

    private var metadataSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("DETAILS")
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundStyle(.tertiary)
                .tracking(0.5)

            metadataRow("Created", date: credential.createdAt)
            metadataRow("Modified", date: credential.updatedAt)
            if let lastUsed = credential.lastUsedAt {
                metadataRow("Last Used", date: lastUsed)
            }
        }
    }

    private func metadataRow(_ label: String, date: Date) -> some View {
        HStack {
            Text(label)
                .font(.caption)
                .foregroundStyle(.tertiary)
            Spacer()
            Text(date, format: .dateTime.month(.abbreviated).day().year().hour().minute())
                .font(.caption)
                .foregroundStyle(.tertiary)
                .monospacedDigit()
        }
    }

    // MARK: - Helpers

    private func copyField(_ value: String, name: String) {
        appState.clipboardManager.copy(value, fieldName: name, clearAfter: appState.settings.clipboardClearTimeout)
        appState.lockManager.recordActivity()
    }

    private var isReused: Bool {
        appState.reusedPasswords.contains(credential.password) && !credential.password.isEmpty
    }
}

/// Reusable detail field row with copy button.
struct DetailFieldRow: View {
    let label: String
    let value: String
    let icon: String
    let onCopy: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundStyle(.tertiary)
                .tracking(0.5)
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(.tertiary)
                    .frame(width: 16)
                Text(value)
                    .font(.callout)
                    .textSelection(.enabled)
                Spacer()
                Button { onCopy() } label: {
                    Image(systemName: "doc.on.doc")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .help("Copy \(label)")
            }
            .padding(8)
            .background(.quaternary.opacity(0.3))
            .clipShape(RoundedRectangle(cornerRadius: 6))
        }
    }
}

/// Flow layout for tags.
struct FlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        layout(proposal: proposal, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func layout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }

        return (CGSize(width: maxWidth, height: y + rowHeight), positions)
    }
}
