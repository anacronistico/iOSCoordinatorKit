import CoordinatorKit
import UIKit

@MainActor
final class HomeCoordinator: FeatureCoordinator<HomeResult> {
    private let username: String
    private let items = [
        "First Detail",
        "Second Detail"
    ]

    init(
        navigationController: UINavigationController,
        username: String,
        onFinish: Completion? = nil
    ) {
        self.username = username
        super.init(navigationController: navigationController, onFinish: onFinish)
    }

    override func start() async {
        let homeViewController = HomeViewController(
            username: username,
            items: items,
            onSelectItem: { [weak self] item in
                self?.showDetail(title: item)
            },
            onLogout: { [weak self] in
                self?.finish(with: .logout)
            },
            onAbout: { [weak self] in
                self?.presentAboutFlow()
            }
        )

        setRoot(homeViewController, animated: true, hideNavigationBar: false)
    }

    private func showDetail(title: String) {
        let detailViewController = DetailViewController(
            titleText: title,
            onClose: { [weak self] in
                self?.pop(animated: true)
            }
        )
        push(detailViewController, animated: true)
    }

    private func presentAboutFlow() {
        var aboutCoordinator: AboutCoordinator?
        aboutCoordinator = AboutCoordinator(
            navigationController: navigationController,
            onFinish: { [weak self] _ in
                guard let self, let aboutCoordinator else { return }
                removeChild(aboutCoordinator)
            }
        )

        guard let aboutCoordinator else { return }
        addChild(aboutCoordinator)
        Task { @MainActor in
            await aboutCoordinator.start()
        }
    }
}
