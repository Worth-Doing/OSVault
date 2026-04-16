import SwiftUI

struct CategoryIcon: View {
    let category: String
    var size: CGFloat = 16

    var body: some View {
        Image(systemName: Self.iconName(for: category))
            .font(.system(size: size))
            .foregroundStyle(Self.iconColor(for: category))
    }

    static func iconName(for category: String) -> String {
        switch category.lowercased() {
        case "social": return "bubble.left.and.bubble.right.fill"
        case "email": return "envelope.fill"
        case "finance", "banking", "bank": return "banknote.fill"
        case "shopping": return "cart.fill"
        case "work": return "briefcase.fill"
        case "development", "dev": return "chevron.left.forwardslash.chevron.right"
        case "entertainment": return "play.circle.fill"
        case "travel": return "airplane"
        case "health": return "heart.fill"
        case "education": return "graduationcap.fill"
        case "cloud", "hosting": return "cloud.fill"
        case "vpn", "security": return "lock.shield.fill"
        case "gaming": return "gamecontroller.fill"
        case "communication": return "phone.fill"
        default: return "key.fill"
        }
    }

    static func iconColor(for category: String) -> Color {
        switch category.lowercased() {
        case "social": return .blue
        case "email": return .orange
        case "finance", "banking", "bank": return .green
        case "shopping": return .purple
        case "work": return .indigo
        case "development", "dev": return .cyan
        case "entertainment": return .pink
        case "travel": return .teal
        case "health": return .red
        case "education": return .mint
        case "cloud", "hosting": return .gray
        case "vpn", "security": return .yellow
        case "gaming": return .purple
        default: return .secondary
        }
    }
}
