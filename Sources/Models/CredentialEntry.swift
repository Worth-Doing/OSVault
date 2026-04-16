import Foundation

/// A single credential stored in the vault.
struct CredentialEntry: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var username: String
    var email: String
    var password: String
    var url: String
    var notes: String
    var tags: [String]
    var category: String
    var isFavorite: Bool
    var createdAt: Date
    var updatedAt: Date
    var lastUsedAt: Date?

    init(
        id: UUID = UUID(),
        title: String = "",
        username: String = "",
        email: String = "",
        password: String = "",
        url: String = "",
        notes: String = "",
        tags: [String] = [],
        category: String = "General",
        isFavorite: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        lastUsedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.username = username
        self.email = email
        self.password = password
        self.url = url
        self.notes = notes
        self.tags = tags
        self.category = category
        self.isFavorite = isFavorite
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.lastUsedAt = lastUsedAt
    }
}
