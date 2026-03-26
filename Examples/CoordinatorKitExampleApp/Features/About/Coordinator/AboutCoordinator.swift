import CoordinatorKit
import UIKit

@MainActor
final class AboutCoordinator: FeatureCoordinator<Void> {
    private let modalNavigationController = UINavigationController()

    override func start() async {
        let aboutViewController = AboutViewController(
            onDone: { [weak self] in
                self?.dismiss(animated: true) { [weak self] in
                    self?.finish()
                }
            },
            onShowDetails: { [weak self] title in
                self?.showDetail(title: title)
            }
        )

        modalNavigationController.viewControllers = [aboutViewController]
        present(modalNavigationController, animated: true, completion: nil)
    }

    private func showDetail(title: String) {
        let detailViewController = AboutDetailViewController(
            titleText: title,
            onDone: { [weak self] in
                self?.dismiss(animated: true) { [weak self] in
                    self?.finish()
                }
            }
        )
        modalNavigationController.pushViewController(detailViewController, animated: true)
    }
}
