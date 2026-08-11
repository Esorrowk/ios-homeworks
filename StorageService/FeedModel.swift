import Foundation

public extension Notification.Name {
    static let feedDidCheckWord = Notification.Name("feedDidCheckWord")
}

public final class FeedModel {
    public static let isCorrectKey = "isCorrect"

    public let secretWord: String

    public init(secretWord: String = "password") {
        self.secretWord = secretWord
    }

    public func check(word: String) {
        let isCorrect = word == secretWord
        NotificationCenter.default.post(
            name: .feedDidCheckWord,
            object: nil,
            userInfo: [FeedModel.isCorrectKey: isCorrect]
        )
    }
}