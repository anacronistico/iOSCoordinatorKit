import UIKit

@MainActor
open class AppCoordinator: BaseCoordinator {
    public let window: UIWindow

    public init(
        window: UIWindow,
        navigationController: UINavigationController = UINavigationController()
    ) {
        self.window = window
        super.init(navigationController: navigationController)
    }

    open override func start() async {
        window.rootViewController = navigationController
        window.makeKeyAndVisible()
        await startAppFlow()
    }

    open func startAppFlow() async {}
}
