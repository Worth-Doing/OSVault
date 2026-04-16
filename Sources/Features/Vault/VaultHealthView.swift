import SwiftUI

/// Password health audit popover — shows vault security summary.
struct VaultHealthView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Label("Vault Health", systemImage: "checkmark.shield.fill")
                    .font(.headline)
                Spacer()
                healthBadge
            }

            if summary.total == 0 {
                Text("No credentials to audit.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            } else {
                VStack(spacing: 10) {
                    // Health score bar
                    VStack(alignment: .leading, spacing: 4) {
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(.quaternary)
                                    .frame(height: 8)
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(scoreColor.gradient)
                                    .frame(width: geo.size.width * summary.healthScore, height: 8)
                            }
                        }
                        .frame(height: 8)

                        Text("\(Int(summary.healthScore * 100))% healthy")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }

                    Divider()

                    // Issue breakdown
                    healthRow(icon: "shield.slash", color: .red, count: summary.weakPasswords, label: "Weak passwords")
                    healthRow(icon: "doc.on.doc", color: .orange, count: summary.reusedPasswords, label: "Reused passwords")
                    healthRow(icon: "key.slash", color: .gray, count: summary.missingPasswords, label: "Missing passwords")
                    healthRow(icon: "clock.badge.exclamationmark", color: .yellow, count: summary.oldPasswords, label: "Passwords older than 1 year")
                }
            }
        }
        .padding(16)
        .frame(width: 300)
    }

    private var summary: VaultHealthSummary {
        appState.vaultHealthSummary
    }

    private var scoreColor: Color {
        if summary.healthScore > 0.8 { return .green }
        if summary.healthScore > 0.5 { return .yellow }
        return .orange
    }

    private var healthBadge: some View {
        Text(summary.issueCount == 0 ? "Excellent" : "\(summary.issueCount) issues")
            .font(.caption)
            .fontWeight(.medium)
            .foregroundStyle(summary.issueCount == 0 ? .green : .orange)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background((summary.issueCount == 0 ? Color.green : Color.orange).opacity(0.1))
            .clipShape(Capsule())
    }

    private func healthRow(icon: String, color: Color, count: Int, label: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(count > 0 ? color : .green)
                .frame(width: 16)
            Text(label)
                .font(.caption)
                .foregroundStyle(count > 0 ? .primary : .secondary)
            Spacer()
            if count > 0 {
                Text("\(count)")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .monospacedDigit()
                    .foregroundStyle(color)
            } else {
                Image(systemName: "checkmark")
                    .font(.caption2)
                    .foregroundStyle(.green)
            }
        }
    }
}
