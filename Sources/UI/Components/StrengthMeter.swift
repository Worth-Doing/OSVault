import SwiftUI

struct StrengthMeter: View {
    let strength: PasswordStrength

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(.quaternary)
                        .frame(height: 6)

                    RoundedRectangle(cornerRadius: 3)
                        .fill(strengthColor.gradient)
                        .frame(width: geo.size.width * strength.score, height: 6)
                        .animation(.easeInOut(duration: 0.3), value: strength)
                }
            }
            .frame(height: 6)

            HStack {
                Text(strength.rawValue)
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundStyle(strengthColor)

                Spacer()

                // Segmented dots
                HStack(spacing: 3) {
                    ForEach(0..<5) { i in
                        Circle()
                            .fill(i < segmentsFilled ? strengthColor : Color.gray.opacity(0.2))
                            .frame(width: 5, height: 5)
                    }
                }
            }
        }
        .accessibilityLabel("Password strength: \(strength.rawValue)")
    }

    private var strengthColor: Color {
        switch strength {
        case .veryWeak: return .red
        case .weak: return .orange
        case .fair: return .yellow
        case .strong: return .green
        case .veryStrong: return .blue
        }
    }

    private var segmentsFilled: Int {
        switch strength {
        case .veryWeak: return 1
        case .weak: return 2
        case .fair: return 3
        case .strong: return 4
        case .veryStrong: return 5
        }
    }
}
