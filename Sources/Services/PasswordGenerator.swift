import Foundation

struct PasswordGeneratorOptions {
    var length: Int = 20
    var includeUppercase: Bool = true
    var includeLowercase: Bool = true
    var includeNumbers: Bool = true
    var includeSymbols: Bool = true
    var excludeAmbiguous: Bool = false

    static let uppercaseChars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    static let lowercaseChars = "abcdefghijklmnopqrstuvwxyz"
    static let numberChars = "0123456789"
    static let symbolChars = "!@#$%^&*()_+-=[]{}|;:',.<>?/~`"
    static let ambiguousChars: Set<Character> = ["0", "O", "o", "l", "1", "I", "|"]
}

enum PasswordGenerator {
    /// Generate a password using rejection sampling to eliminate modulo bias.
    static func generate(with options: PasswordGeneratorOptions) -> String {
        var characterPool = ""

        if options.includeUppercase {
            characterPool += PasswordGeneratorOptions.uppercaseChars
        }
        if options.includeLowercase {
            characterPool += PasswordGeneratorOptions.lowercaseChars
        }
        if options.includeNumbers {
            characterPool += PasswordGeneratorOptions.numberChars
        }
        if options.includeSymbols {
            characterPool += PasswordGeneratorOptions.symbolChars
        }

        if options.excludeAmbiguous {
            characterPool = String(characterPool.filter { !PasswordGeneratorOptions.ambiguousChars.contains($0) })
        }

        guard !characterPool.isEmpty else { return "" }

        let poolArray = Array(characterPool)
        var password = [Character]()
        password.reserveCapacity(options.length)

        for _ in 0..<options.length {
            password.append(unbiasedRandomCharacter(from: poolArray))
        }

        // Ensure at least one character from each enabled category.
        var guaranteedSources: [String] = []
        if options.includeUppercase { guaranteedSources.append(PasswordGeneratorOptions.uppercaseChars) }
        if options.includeLowercase { guaranteedSources.append(PasswordGeneratorOptions.lowercaseChars) }
        if options.includeNumbers { guaranteedSources.append(PasswordGeneratorOptions.numberChars) }
        if options.includeSymbols { guaranteedSources.append(PasswordGeneratorOptions.symbolChars) }

        for source in guaranteedSources {
            let filtered = options.excludeAmbiguous
                ? Array(source.filter { !PasswordGeneratorOptions.ambiguousChars.contains($0) })
                : Array(source)
            guard !filtered.isEmpty, password.count > 0 else { continue }
            let ch = unbiasedRandomCharacter(from: filtered)
            let pos = unbiasedRandomIndex(count: password.count)
            password[pos] = ch
        }

        return String(password)
    }

    /// Rejection sampling: discard random bytes that would cause modulo bias.
    private static func unbiasedRandomCharacter(from pool: [Character]) -> Character {
        let count = pool.count
        let limit = 256 - (256 % count) // largest multiple of count that fits in UInt8
        var randomByte: UInt8 = 0
        repeat {
            _ = SecRandomCopyBytes(kSecRandomDefault, 1, &randomByte)
        } while Int(randomByte) >= limit
        return pool[Int(randomByte) % count]
    }

    private static func unbiasedRandomIndex(count: Int) -> Int {
        let limit = 256 - (256 % count)
        var randomByte: UInt8 = 0
        repeat {
            _ = SecRandomCopyBytes(kSecRandomDefault, 1, &randomByte)
        } while Int(randomByte) >= limit
        return Int(randomByte) % count
    }
}

/// Password strength evaluation with entropy-based scoring.
enum PasswordStrength: String, Equatable {
    case veryWeak = "Very Weak"
    case weak = "Weak"
    case fair = "Fair"
    case strong = "Strong"
    case veryStrong = "Very Strong"

    var score: Double {
        switch self {
        case .veryWeak: return 0.1
        case .weak: return 0.3
        case .fair: return 0.5
        case .strong: return 0.75
        case .veryStrong: return 1.0
        }
    }

    static func evaluate(_ password: String) -> PasswordStrength {
        guard !password.isEmpty else { return .veryWeak }

        var score = 0

        // Length scoring
        if password.count >= 8 { score += 1 }
        if password.count >= 12 { score += 1 }
        if password.count >= 16 { score += 1 }
        if password.count >= 24 { score += 2 }

        // Character class diversity
        let hasUpper = password.contains(where: { $0.isUppercase })
        let hasLower = password.contains(where: { $0.isLowercase })
        let hasDigit = password.contains(where: { $0.isNumber })
        let hasSymbol = password.contains(where: { !$0.isLetter && !$0.isNumber })

        let classCount = [hasUpper, hasLower, hasDigit, hasSymbol].filter { $0 }.count
        score += classCount

        // Penalize repeated characters
        let uniqueRatio = Double(Set(password).count) / Double(password.count)
        if uniqueRatio < 0.3 { score -= 2 }
        else if uniqueRatio < 0.5 { score -= 1 }

        // Penalize pure single-character repetition
        if let first = password.first, password.allSatisfy({ $0 == first }) {
            return .veryWeak
        }

        // Penalize sequential patterns (abc, 123)
        let chars = Array(password.unicodeScalars.map { Int($0.value) })
        var sequentialCount = 0
        for i in 1..<chars.count {
            if abs(chars[i] - chars[i-1]) == 1 { sequentialCount += 1 }
        }
        if sequentialCount > password.count / 2 { score -= 1 }

        switch score {
        case ...1: return .veryWeak
        case 2...3: return .weak
        case 4...5: return .fair
        case 6...7: return .strong
        default: return .veryStrong
        }
    }

    /// Minimum strength required for master password.
    static let minimumForMaster: PasswordStrength = .fair

    static func meetsMinimumForMaster(_ password: String) -> Bool {
        let strength = evaluate(password)
        return strength.score >= minimumForMaster.score
    }
}
