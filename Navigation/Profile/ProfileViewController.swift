import UIKit
import StorageService

final class ProfileViewController: UIViewController {
    private let user: User
    private let profileHeaderView = ProfileHeaderView()

    init(user: User) {
        self.user = user
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private lazy var actionButton = CustomButton(
        title: "Push",
        titleColor: .white,
        backgroundColor: .systemBlue,
        cornerRadius: 4
    ) { }

    private lazy var photosButton = CustomButton(
        title: "Photos",
        titleColor: .white,
        backgroundColor: .systemBlue,
        cornerRadius: 4
    ) { [weak self] in
        self?.photosButtonPressed()
    }

    @objc
    private func photosButtonPressed() {
        navigationController?.pushViewController(PhotosViewController(), animated: true)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = user.fullName
        #if DEBUG
        view.backgroundColor = .lightGray
        #else
        view.backgroundColor = .systemBlue
        #endif
        profileHeaderView.configure(with: user)
        profileHeaderView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(profileHeaderView)
        view.addSubview(photosButton)
        view.addSubview(actionButton)
        applyShadow(to: [actionButton, photosButton])
        setupConstraints()
    }

    private func applyShadow(to buttons: [UIView]) {
        buttons.forEach { button in
            button.layer.shadowColor = UIColor.black.cgColor
            button.layer.shadowOffset = CGSize(width: 4, height: 4)
            button.layer.shadowRadius = 4
            button.layer.shadowOpacity = 0.7
        }
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            profileHeaderView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            profileHeaderView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            profileHeaderView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            profileHeaderView.heightAnchor.constraint(equalToConstant: 220),

            photosButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            photosButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            photosButton.topAnchor.constraint(equalTo: profileHeaderView.bottomAnchor, constant: 24),
            photosButton.heightAnchor.constraint(equalToConstant: 50),

            actionButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            actionButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            actionButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            actionButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
}