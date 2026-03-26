import UIKit

@MainActor
public protocol Coordinator: AnyObject {
    var parent: (any Coordinator)? { get set }
    var children: [any Coordinator] { get }
    var navigationController: UINavigationController { get }

    func start() async
    func addChild(_ coordinator: any Coordinator)
    func removeChild(_ coordinator: any Coordinator)

    func setRoot(
        _ viewController: UIViewController,
        animated: Bool,
        hideNavigationBar: Bool
    )
    func push(_ viewController: UIViewController, animated: Bool)
    @discardableResult
    func pop(animated: Bool) -> UIViewController?
    func present(
        _ viewController: UIViewController,
        animated: Bool,
        completion: (() -> Void)?
    )
    func dismiss(
        animated: Bool,
        completion: (() -> Void)?
    )
}
