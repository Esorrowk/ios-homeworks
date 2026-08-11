import UIKit
import StorageService

struct FeedGuessResult {
    let text: String
    let color: UIColor
}

final class FeedViewModel {
    let feedModel: FeedModel
    let posts: [Post]

    var onGuessResultChanged: (() -> Void)?

    private(set) var guessResult: FeedGuessResult? {
        didSet {
            onGuessResultChanged?()
        }
    }

    init(feedModel: FeedModel = FeedModel(secretWord: "password"), posts: [Post] = postExamples) {
        self.feedModel = feedModel
        self.posts = posts
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(feedDidCheckWord(_:)),
            name: .feedDidCheckWord,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    func checkGuess(_ word: String?) {
        guard
            let word = word?.trimmingCharacters(in: .whitespacesAndNewlines),
            !word.isEmpty
        else {
            return
        }
        feedModel.check(word: word)
    }

    @objc
    private func feedDidCheckWord(_ notification: Notification) {
        guard let isCorrect = notification.userInfo?[FeedModel.isCorrectKey] as? Bool else {
            return
        }
        guessResult = FeedGuessResult(
            text: isCorrect ? "Верно" : "Неверно",
            color: isCorrect ? .systemGreen : .systemRed
        )
    }
}