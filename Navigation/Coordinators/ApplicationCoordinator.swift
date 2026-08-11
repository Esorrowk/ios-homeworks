import UIKit
import StorageService

final class ApplicationCoordinator: Coordinator {
    private let window: UIWindow
    private var childCoordinators: [Coordinator] = []
    private let tabBarController = UITabBarController()

    init(window: UIWindow) {
        self.window = window
    }

    func start() {
        let feedCoordinator = FeedCoordinator()
        childCoordinators.append(feedCoordinator)
        feedCoordinator.start()

        let profileCoordinator = ProfileCoordinator(loginFactory: MyLoginFactory())
        childCoordinators.append(profileCoordinator)
        profileCoordinator.start()

        tabBarController.viewControllers = [
            feedCoordinator.navigationController,
            profileCoordinator.navigationController
        ]
        tabBarController.selectedIndex = 0

        window.rootViewController = tabBarController
        window.makeKeyAndVisible()
    }
}