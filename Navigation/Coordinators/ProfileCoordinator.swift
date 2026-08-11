import UIKit
import StorageService

final class ProfileCoordinator: Coordinator {
    let navigationController: UINavigationController
    private let loginFactory: any LoginFactory

    init(
        navigationController: UINavigationController = UINavigationController(),
        loginFactory: any LoginFactory
    ) {
        self.navigationController = navigationController
        self.loginFactory = loginFactory
    }

    func start() {
        let loginViewController = LogInViewController()
        loginViewController.loginDelegate = loginFactory.makeLoginInspector()
        loginViewController.onLoginSuccess = { [weak self] user in
            self?.showProfile(user)
        }

        navigationController.tabBarItem = UITabBarItem(
            title: "Профиль",
            image: UIImage(systemName: "person.crop.circle"),
            tag: 1
        )
        navigationController.viewControllers = [loginViewController]
    }

    private func showProfile(_ user: User) {
        let profileViewController = ProfileViewController(user: user)
        profileViewController.onPhotos = { [weak self] in
            self?.showPhotos()
        }
        navigationController.pushViewController(profileViewController, animated: true)
    }

    private func showPhotos() {
        navigationController.pushViewController(PhotosViewController(), animated: true)
    }
}