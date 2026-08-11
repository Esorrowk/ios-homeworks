import UIKit
import StorageService

final class FeedViewController: UIViewController {
    private let postIdent = "post"
    private let posts = postExamples
    private let feedModel = FeedModel(secretWord: "password")

    private lazy var guessTextField: UITextField = {
        let textField = UITextField()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.placeholder = "Введите слово"
        textField.textColor = .black
        textField.font = .systemFont(ofSize: 16)
        textField.borderStyle = .roundedRect
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.clearButtonMode = .whileEditing
        return textField
    }()

    private lazy var checkGuessButton = CustomButton(
        title: "Проверить",
        titleColor: .white,
        backgroundColor: .systemBlue,
        cornerRadius: 10
    ) { [weak self] in
        self?.checkGuessPressed()
    }

    private lazy var resultLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 17, weight: .medium)
        return label
    }()

    private lazy var guessStackView: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [guessTextField, checkGuessButton, resultLabel])
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 12
        return stackView
    }()

    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(PostTableViewCell.self, forCellReuseIdentifier: postIdent)
        return tableView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Лента"
        view.backgroundColor = .systemBackground
        setupView()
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

    private func setupView() {
        view.addSubview(guessStackView)
        view.addSubview(tableView)
        tableView.dataSource = self
        tableView.delegate = self

        NSLayoutConstraint.activate([
            guessStackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            guessStackView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            guessStackView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),

            checkGuessButton.heightAnchor.constraint(equalToConstant: 50),

            tableView.topAnchor.constraint(equalTo: guessStackView.bottomAnchor, constant: 16),
            tableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }

    private func checkGuessPressed() {
        guard
            let word = guessTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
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
        resultLabel.text = isCorrect ? "Верно" : "Неверно"
        resultLabel.textColor = isCorrect ? .systemGreen : .systemRed
    }
}

extension FeedViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        posts.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: postIdent, for: indexPath) as! PostTableViewCell
        cell.configPostArray(post: posts[indexPath.row])
        return cell
    }
}

extension FeedViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let postViewController = PostViewController(post: posts[indexPath.row])
        navigationController?.pushViewController(postViewController, animated: true)
    }
}