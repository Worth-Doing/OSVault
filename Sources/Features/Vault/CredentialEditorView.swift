import SwiftUI

struct CredentialEditorView: View {
    enum Mode {
        case add
        case edit(CredentialEntry)
    }

    let mode: Mode
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    @State private var title = ""
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var url = ""
    @State private var notes = ""
    @State private var category = "General"
    @State private var tagsText = ""
    @State private var isFavorite = false
    @State private var showGenerator = false
    @FocusState private var focusedField: Field?

    enum Field: Hashable { case title, username, email, password, url, notes }

    private let categories = [
        "General", "Social", "Email", "Finance", "Shopping",
        "Work", "Development", "Entertainment", "Travel",
        "Health", "Education", "Cloud", "VPN", "Gaming", "Communication"
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(isEditing ? "Edit Credential" : "New Credential")
                        .font(.headline)
                    if isEditing {
                        Text("Editing \"\(title.isEmpty ? "Untitled" : title)\"")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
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

            ScrollView {
                VStack(spacing: 18) {
                    // Service Name — prominent
                    FormField(label: "Service / App Name") {
                        TextField("e.g. Gmail, GitHub, Netflix", text: $title)
                            .textFieldStyle(.roundedBorder)
                            .focused($focusedField, equals: .title)
                    }

                    // Credentials row
                    HStack(spacing: 12) {
                        FormField(label: "Username") {
                            TextField("Username", text: $username)
                                .textFieldStyle(.roundedBorder)
                                .focused($focusedField, equals: .username)
                        }
                        FormField(label: "Email") {
                            TextField("Email", text: $email)
                                .textFieldStyle(.roundedBorder)
                                .focused($focusedField, equals: .email)
                        }
                    }

                    // Password with generator
                    FormField(label: "Password") {
                        HStack(spacing: 8) {
                            SecureFieldView(label: "", text: $password, isEditable: true)
                            Button {
                                showGenerator = true
                            } label: {
                                Image(systemName: "wand.and.stars")
                                    .font(.title3)
                            }
                            .buttonStyle(.bordered)
                            .help("Generate Password")
                        }
                    }

                    if !password.isEmpty {
                        StrengthMeter(strength: PasswordStrength.evaluate(password))
                            .transition(.opacity.combined(with: .scale(scale: 0.95)))
                    }

                    FormField(label: "Website URL") {
                        TextField("https://example.com", text: $url)
                            .textFieldStyle(.roundedBorder)
                            .focused($focusedField, equals: .url)
                    }

                    // Category + Tags
                    HStack(spacing: 12) {
                        FormField(label: "Category") {
                            Picker("", selection: $category) {
                                ForEach(categories, id: \.self) { cat in
                                    Label(cat, systemImage: CategoryIcon.iconName(for: cat))
                                        .tag(cat)
                                }
                            }
                            .labelsHidden()
                        }

                        FormField(label: "Tags (comma-separated)") {
                            TextField("personal, important", text: $tagsText)
                                .textFieldStyle(.roundedBorder)
                        }
                    }

                    FormField(label: "Notes") {
                        TextEditor(text: $notes)
                            .font(.callout)
                            .scrollContentBackground(.hidden)
                            .frame(minHeight: 80, maxHeight: 160)
                            .padding(8)
                            .background(.quaternary.opacity(0.3))
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                            .focused($focusedField, equals: .notes)
                    }

                    Toggle(isOn: $isFavorite) {
                        Label("Favorite", systemImage: isFavorite ? "star.fill" : "star")
                    }
                    .toggleStyle(.switch)
                }
                .padding(20)
            }

            Divider()

            // Action buttons
            HStack {
                Button("Cancel") { dismiss() }
                    .buttonStyle(.bordered)
                    .keyboardShortcut(.escape, modifiers: [])

                Spacer()

                Button(isEditing ? "Save Changes" : "Add Credential") {
                    save()
                }
                .buttonStyle(.borderedProminent)
                .disabled(title.isEmpty)
                .keyboardShortcut(.return, modifiers: .command)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
        }
        .frame(width: 540, height: 660)
        .onAppear {
            loadExisting()
            focusedField = .title
        }
        .sheet(isPresented: $showGenerator) {
            PasswordGeneratorView(onUse: { generated in
                password = generated
                showGenerator = false
            })
        }
    }

    private var isEditing: Bool {
        if case .edit = mode { return true }
        return false
    }

    private func loadExisting() {
        guard case .edit(let entry) = mode else { return }
        title = entry.title
        username = entry.username
        email = entry.email
        password = entry.password
        url = entry.url
        notes = entry.notes
        category = entry.category
        tagsText = entry.tags.joined(separator: ", ")
        isFavorite = entry.isFavorite
    }

    private func save() {
        let tags = tagsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        switch mode {
        case .add:
            let entry = CredentialEntry(
                title: title,
                username: username,
                email: email,
                password: password,
                url: url,
                notes: notes,
                tags: tags,
                category: category,
                isFavorite: isFavorite
            )
            appState.addCredential(entry)

        case .edit(let existing):
            var updated = existing
            updated.title = title
            updated.username = username
            updated.email = email
            updated.password = password
            updated.url = url
            updated.notes = notes
            updated.tags = tags
            updated.category = category
            updated.isFavorite = isFavorite
            appState.updateCredential(updated)
        }

        dismiss()
    }
}
