import UIKit
import QuartzCore
import StorageService

final class LogInViewController: UIViewController {
    var loginDelegate: LoginViewControllerDelegate?
    var onLoginSuccess: ((User) -> Void)?

    private let keyboardObserverCenter = NotificationCenter.default

    private let scrollView: UIScrollView = {
        let view = UIScrollView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.keyboardDismissMode = .interactive
        return view
    }()

    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let logoImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.image = UIImage(named: "Logo") ?? UIImage(named: "logo")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let credentialsContainerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor(white: 0.94, alpha: 1)
        view.layer.cornerRadius = 10
        view.layer.borderWidth = 0.5
        view.layer.borderColor = UIColor.lightGray.cgColor
        view.clipsToBounds = true
        return view
    }()

    private let loginTextField: UITextField = {
        let textField = UITextField()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.placeholder = "Email of phone"
        textField.backgroundColor = .clear
        textField.textColor = .black
        textField.font = .systemFont(ofSize: 16)
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.clearButtonMode = .whileEditing
        textField.keyboardType = .emailAddress
        textField.returnKeyType = .next
        textField.text = "user"
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        textField.leftViewMode = .always
        return textField
    }()

    private let passwordTextField: UITextField = {
        let textField = UITextField()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.placeholder = "Password"
        textField.backgroundColor = .clear
        textField.textColor = .black
        textField.font = .systemFont(ofSize: 16)
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.isSecureTextEntry = true
        textField.returnKeyType = .done
        textField.text = "password"
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        textField.leftViewMode = .always
        return textField
    }()

    private let separatorView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor.lightGray.withAlphaComponent(0.6)
        return view
    }()

    private lazy var logInButton = CustomButton(
        title: "Log In",
        titleColor: .white,
        cornerRadius: 10,
        titleFont: .systemFont(ofSize: 16, weight: .medium),
        clipsToBounds: true
    ) { [weak self] in
        self?.logInButtonPressed()
    }

    private lazy var bruteForceButton = CustomButton(
        title: "Подобрать пароль",
        titleColor: .white,
        backgroundColor: .systemGray,
        cornerRadius: 10,
        titleFont: .systemFont(ofSize: 16, weight: .medium),
        clipsToBounds: true
    ) { [weak self] in
        self?.guessPassword()
    }

    private lazy var activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()

    private let bruteForce = BruteForce()
    private let passwordSymbols = BruteForce.symbols

    private var currentFirstResponder: UITextField? {
        if loginTextField.isFirstResponder {
            return loginTextField
        }
        if passwordTextField.isFirstResponder {
            return passwordTextField
        }
        return nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(white: 0.95, alpha: 1)
        setupView()
        setupConstraints()
        setupButtonBackground()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.navigationBar.isHidden = true
        registerForKeyboardNotifications()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.navigationBar.isHidden = false
        unregisterFromKeyboardNotifications()
    }

    private func setupView() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        contentView.addSubview(logoImageView)
        contentView.addSubview(credentialsContainerView)
        contentView.addSubview(logInButton)
        contentView.addSubview(bruteForceButton)

        credentialsContainerView.addSubview(loginTextField)
        credentialsContainerView.addSubview(separatorView)
        credentialsContainerView.addSubview(passwordTextField)
        credentialsContainerView.addSubview(activityIndicator)

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)

        loginTextField.delegate = self
        passwordTextField.delegate = self
    }

    private func setupConstraints() {
        let separatorHeight = 1 / traitCollection.displayScale

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            contentView.heightAnchor.constraint(greaterThanOrEqualTo: scrollView.frameLayoutGuide.heightAnchor),

            logoImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            logoImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 120),
            logoImageView.widthAnchor.constraint(equalToConstant: 100),
            logoImageView.heightAnchor.constraint(equalToConstant: 100),

            credentialsContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            credentialsContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            credentialsContainerView.topAnchor.constraint(equalTo: logoImageView.bottomAnchor, constant: 120),
            credentialsContainerView.heightAnchor.constraint(equalToConstant: 100 + separatorHeight),

            loginTextField.topAnchor.constraint(equalTo: credentialsContainerView.topAnchor),
            loginTextField.leadingAnchor.constraint(equalTo: credentialsContainerView.leadingAnchor),
            loginTextField.trailingAnchor.constraint(equalTo: credentialsContainerView.trailingAnchor),
            loginTextField.heightAnchor.constraint(equalToConstant: 50),

            separatorView.topAnchor.constraint(equalTo: loginTextField.bottomAnchor),
            separatorView.leadingAnchor.constraint(equalTo: credentialsContainerView.leadingAnchor),
            separatorView.trailingAnchor.constraint(equalTo: credentialsContainerView.trailingAnchor),
            separatorView.heightAnchor.constraint(equalToConstant: separatorHeight),

            passwordTextField.topAnchor.constraint(equalTo: separatorView.bottomAnchor),
            passwordTextField.leadingAnchor.constraint(equalTo: credentialsContainerView.leadingAnchor),
            passwordTextField.trailingAnchor.constraint(equalTo: credentialsContainerView.trailingAnchor),
            passwordTextField.heightAnchor.constraint(equalToConstant: 50),

            activityIndicator.centerYAnchor.constraint(equalTo: passwordTextField.centerYAnchor),
            activityIndicator.trailingAnchor.constraint(equalTo: credentialsContainerView.trailingAnchor, constant: -8),

            logInButton.topAnchor.constraint(equalTo: credentialsContainerView.bottomAnchor, constant: 16),
            logInButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            logInButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            logInButton.heightAnchor.constraint(equalToConstant: 50),

            bruteForceButton.topAnchor.constraint(equalTo: logInButton.bottomAnchor, constant: 8),
            bruteForceButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            bruteForceButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            bruteForceButton.heightAnchor.constraint(equalToConstant: 44),
            bruteForceButton.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -16)
        ])
    }

    private func setupButtonBackground() {
        if let buttonBackground = UIImage(named: "blue_pixel") ?? UIImage(named: "pixel_blue") {
            let stretchable = buttonBackground.resizableImage(withCapInsets: .zero, resizingMode: .stretch)
            logInButton.setBackgroundImage(stretchable, for: .normal)
        } else {
            logInButton.backgroundColor = UIColor(named: "ColorSet") ?? .systemBlue
        }
    }

    private func registerForKeyboardNotifications() {
        keyboardObserverCenter.addObserver(self, selector: #selector(handleKeyboardWillShow(notification:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        keyboardObserverCenter.addObserver(self, selector: #selector(handleKeyboardWillHide(notification:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    private func unregisterFromKeyboardNotifications() {
        keyboardObserverCenter.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
        keyboardObserverCenter.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    @objc
    private func handleKeyboardWillShow(notification: Notification) {
        guard
            let userInfo = notification.userInfo,
            let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect
        else {
            return
        }

        let keyboardHeight = keyboardFrame.height - view.safeAreaInsets.bottom
        let contentInsets = UIEdgeInsets(top: 0, left: 0, bottom: max(0, keyboardHeight) + 16, right: 0)
        scrollView.contentInset = contentInsets
        scrollView.verticalScrollIndicatorInsets = contentInsets

        guard let activeField = currentFirstResponder else {
            return
        }

        let keyboardFrameInView = view.convert(keyboardFrame, from: nil)
        let activeFieldFrameInView = activeField.convert(activeField.bounds, to: view)
        if activeFieldFrameInView.maxY > keyboardFrameInView.minY {
            let targetRect = activeField.convert(activeField.bounds, to: scrollView).insetBy(dx: 0, dy: -16)
            scrollView.scrollRectToVisible(targetRect, animated: true)
        }
    }

    @objc
    private func handleKeyboardWillHide(notification: Notification) {
        scrollView.contentInset = .zero
        scrollView.verticalScrollIndicatorInsets = .zero
    }

    private func userService() -> any UserService {
        #if DEBUG
        return TestUserService(user: testUser)
        #else
        return CurrentUserService(user: currentUser)
        #endif
    }

    private var currentUser: User {
        User(
            login: "user",
            fullName: "Hipster Cat",
            avatar: UIImage(named: "profile") ?? UIImage(),
            status: "Listening to music"
        )
    }

    private var testUser: User {
        User(
            login: "user",
            fullName: "Test User",
            avatar: UIImage(named: "profile") ?? UIImage(),
            status: "Ready to work"
        )
    }

    @objc
    private func logInButtonPressed() {
        let login = loginTextField.text ?? ""
        let password = passwordTextField.text ?? ""

        guard loginDelegate?.check(login: login, password: password) == true else {
            showLoginError()
            return
        }

        let service = userService()

        guard let user = service.getUser(login: login) else {
            showLoginError()
            return
        }

        onLoginSuccess?(user)
    }

    private func generateRandomPassword(length: Int = Int.random(in: 3...4)) -> String {
        String((0..<length).compactMap { _ in passwordSymbols.randomElement() })
    }

    private func guessPassword() {
        guard !activityIndicator.isAnimating else {
            return
        }

        let startTime = CACurrentMediaTime()
        let password = generateRandomPassword()

        activityIndicator.startAnimating()

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self else { return }
            let foundPassword = self.bruteForce.bruteForce(passwordToUnlock: password)
            let elapsedTime = CACurrentMediaTime() - startTime

            DispatchQueue.main.async {
                self.passwordTextField.text = foundPassword
                self.passwordTextField.isSecureTextEntry = false
                self.activityIndicator.stopAnimating()
                NSLog("BRUTE FORCE: секрет %@ -> найден %@ за %.2f с", password, foundPassword, elapsedTime)
            }
        }
    }

    private func showLoginError() {
        let alertController = UIAlertController(title: "Ошибка", message: "Неверный логин", preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "OK", style: .default))
        present(alertController, animated: true)
    }

    @objc
    private func dismissKeyboard() {
        view.endEditing(true)
    }
}

extension LogInViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField === loginTextField {
            passwordTextField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
        }
        return true
    }
}
