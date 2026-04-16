import SwiftUI

struct SidebarView: View {
    @EnvironmentObject var appState: AppState
    @State private var showHealthPopover = false

    var body: some View {
        List(selection: Binding<String?>(
            get: { sidebarSelection },
            set: { applySidebarSelection($0) }
        )) {
            Section("Vault") {
                sidebarRow("All Items", icon: "tray.full.fill", color: .blue, count: appState.credentials.count)
                    .tag("all")

                sidebarRow("Favorites", icon: "star.fill", color: .yellow, count: favoritesCount)
                    .tag("favorites")

                sidebarRow("Recently Used", icon: "clock.fill", color: .green, count: recentCount)
                    .tag("recent")
            }

            if !appState.allCategories.isEmpty {
                Section("Categories") {
                    ForEach(appState.allCategories, id: \.self) { category in
                        Label {
                            HStack {
                                Text(category)
                                Spacer()
                                badgeCount(categoryCount(category))
                            }
                        } icon: {
                            CategoryIcon(category: category, size: 14)
                        }
                        .tag("cat:\(category)")
                    }
                }
            }

            Section("Security") {
                Button {
                    showHealthPopover.toggle()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: healthIcon)
                            .foregroundStyle(healthColor)
                            .frame(width: 16)
                        Text("Vault Health")
                            .foregroundStyle(.primary)
                        Spacer()
                        if appState.vaultHealthSummary.issueCount > 0 {
                            Text("\(appState.vaultHealthSummary.issueCount)")
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(healthColor)
                                .clipShape(Capsule())
                        }
                    }
                }
                .buttonStyle(.plain)
                .popover(isPresented: $showHealthPopover, arrowEdge: .trailing) {
                    VaultHealthView()
                        .environmentObject(appState)
                }
            }
        }
        .listStyle(.sidebar)
        .frame(minWidth: 190, idealWidth: 230, maxWidth: 280)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                Divider()
                HStack(spacing: 12) {
                    Button {
                        appState.lockVault()
                    } label: {
                        Label("Lock", systemImage: "lock.fill")
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                    .help("Lock Vault (⌘L)")

                    Spacer()

                    Text("\(appState.credentials.count) items")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .monospacedDigit()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            }
        }
    }

    // MARK: - Row Builder

    private func sidebarRow(_ title: String, icon: String, color: Color, count: Int) -> some View {
        Label {
            HStack {
                Text(title)
                Spacer()
                badgeCount(count)
            }
        } icon: {
            Image(systemName: icon)
                .foregroundStyle(color)
        }
    }

    @ViewBuilder
    private func badgeCount(_ count: Int) -> some View {
        if count > 0 {
            Text("\(count)")
                .font(.caption2)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)
                .monospacedDigit()
                .padding(.horizontal, 7)
                .padding(.vertical, 2)
                .background(.quaternary)
                .clipShape(Capsule())
        }
    }

    // MARK: - Selection

    private var sidebarSelection: String {
        if appState.showFavoritesOnly { return "favorites" }
        if let cat = appState.selectedCategory {
            if cat == "__recent__" { return "recent" }
            return "cat:\(cat)"
        }
        return "all"
    }

    private func applySidebarSelection(_ selection: String?) {
        guard let selection else { return }
        switch selection {
        case "all":
            appState.showFavoritesOnly = false
            appState.selectedCategory = nil
        case "favorites":
            appState.showFavoritesOnly = true
            appState.selectedCategory = nil
        case "recent":
            appState.showFavoritesOnly = false
            appState.selectedCategory = "__recent__"
        default:
            if selection.hasPrefix("cat:") {
                appState.showFavoritesOnly = false
                appState.selectedCategory = String(selection.dropFirst(4))
            }
        }
    }

    // MARK: - Counts

    private var favoritesCount: Int {
        appState.credentials.filter(\.isFavorite).count
    }

    private var recentCount: Int {
        appState.credentials.filter { $0.lastUsedAt != nil }.count
    }

    private func categoryCount(_ category: String) -> Int {
        appState.credentials.filter { $0.category == category }.count
    }

    // MARK: - Health

    private var healthIcon: String {
        let summary = appState.vaultHealthSummary
        if summary.issueCount == 0 { return "checkmark.shield.fill" }
        if summary.healthScore > 0.7 { return "shield.fill" }
        return "exclamationmark.shield.fill"
    }

    private var healthColor: Color {
        let summary = appState.vaultHealthSummary
        if summary.issueCount == 0 { return .green }
        if summary.healthScore > 0.7 { return .yellow }
        return .orange
    }
}
