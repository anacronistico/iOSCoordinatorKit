import UIKit

@MainActor
open class BaseCoordinator: Coordinator {
    public weak var parent: (any Coordinator)?
    public private(set) var children: [any Coordinator] = []
    public let navigationController: UINavigationController

    public init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }

    open func start() async {}

    open func addChild(_ coordinator: any Coordinator) {
        let identifier = ObjectIdentifier(coordinator)
        guard !children.contains(where: { ObjectIdentifier($0) == identifier }) else {
            return
        }

        coordinator.parent = self
        children.append(coordinator)
    }

    open func removeChild(_ coordinator: any Coordinator) {
        let identifier = ObjectIdentifier(coordinator)
        children.removeAll { ObjectIdentifier($0) == identifier }

        if let parent = coordinator.parent, ObjectIdentifier(parent) == ObjectIdentifier(self) {
            coordinator.parent = nil
        }
    }

    open func setRoot(
        _ viewController: UIViewController,
        animated: Bool = false,
        hideNavigationBar: Bool = false
    ) {
        navigationController.setNavigationBarHidden(hideNavigationBar, animated: false)
        navigationController.setViewControllers([viewController], animated: animated)
    }

    open func push(_ viewController: UIViewController, animated: Bool = true) {
        navigationController.pushViewController(viewController, animated: animated)
    }

    @discardableResult
    open func pop(animated: Bool = true) -> UIViewController? {
        navigationController.popViewController(animated: animated)
    }

    open func present(
        _ viewController: UIViewController,
        animated: Bool = true,
        completion: (() -> Void)? = nil
    ) {
        topPresenter.present(viewController, animated: animated, completion: completion)
    }

    open func dismiss(
        animated: Bool = true,
        completion: (() -> Void)? = nil
    ) {
        topPresenter.dismiss(animated: animated, completion: completion)
    }

    private var topPresenter: UIViewController {
        var presenter: UIViewController = navigationController.visibleViewController ?? navigationController

        while let presentedViewController = presenter.presentedViewController {
            presenter = presentedViewController
        }

        return presenter
    }
}
