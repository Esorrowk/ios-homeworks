import UIKit

final class InfoViewController: UIViewController {
    private lazy var showAlertButton = CustomButton(
        title: "Показать предупреждение",
        titleColor: .systemBlue,
        titleFont: .systemFont(ofSize: 17, weight: .medium)
    ) { [weak self] in
        self?.showAlert()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Информация"
        view.backgroundColor = .systemBackground
        setupNavigationBar()
        setupView()
    }

    private func setupNavigationBar() {
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(closeScreen)
        )
    }

    private func setupView() {
        view.addSubview(showAlertButton)

        NSLayoutConstraint.activate([
            showAlertButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            showAlertButton.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    @objc
    private func closeScreen() {
        dismiss(animated: true)
    }

    @objc
    private func showAlert() {
        let alertController = UIAlertController(
            title: "Внимание",
            message: "Это тестовый UIAlertController",
            preferredStyle: .alert
        )

        let confirmAction = UIAlertAction(title: "ОК", style: .default) { _ in
            print("Нажато действие: ОК")
        }

        let cancelAction = UIAlertAction(title: "Отмена", style: .cancel) { _ in
            print("Нажато действие: Отмена")
        }

        alertController.addAction(confirmAction)
        alertController.addAction(cancelAction)

        present(alertController, animated: true)
    }
}
