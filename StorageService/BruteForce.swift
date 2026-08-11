import Foundation

nonisolated public final class BruteForce {
    public static let symbols = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"

    private let charset = Array(BruteForce.symbols)

    nonisolated public init() {}

    public func bruteForce(passwordToUnlock: String) -> String {
        for length in 1...passwordToUnlock.count {
            var guess = Array(repeating: charset[0], count: length)
            while true {
                let candidate = String(guess)
                if candidate == passwordToUnlock {
                    return candidate
                }
                if !increment(&guess) {
                    break
                }
            }
        }
        return ""
    }

    private func increment(_ guess: inout [Character]) -> Bool {
        var index = guess.count - 1
        while index >= 0 {
            guard let position = charset.firstIndex(of: guess[index]) else {
                return false
            }
            if position < charset.count - 1 {
                guess[index] = charset[position + 1]
                for lowerIndex in (index + 1)..<guess.count {
                    guess[lowerIndex] = charset[0]
                }
                return true
            }
            index -= 1
        }
        return false
    }
}