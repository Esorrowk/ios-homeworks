import UIKit
import StorageService

final class FeedCoordinator: Coordinator {
    let navigationController: UINavigationController

    init(navigationController: UINavigationController = UINavigationController()) {
        self.navigationController = navigationController
    }

    func start() {
        let feedViewController = FeedViewController()
        feedViewController.onPostSelected = { [weak self] post in
            self?.showPost(post)
        }

        navigationController.tabBarItem = UITabBarItem(
            title: "Лента",
            image: UIImage(systemName: "list.bullet.rectangle"),
            tag: 0
        )
        navigationController.viewControllers = [feedViewController]
    }

    private func showPost(_ post: Post) {
        navigationController.pushViewController(PostViewController(post: post), animated: true)
    }
}