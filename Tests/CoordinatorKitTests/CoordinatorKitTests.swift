import Testing
@testable import CoordinatorKit

import UIKit

@MainActor
@Suite("Coordinator lifecycle")
struct CoordinatorLifecycleTests {
    @Test("Adding a child retains it once and links the parent")
    func addChildRetainsAndLinksParent() throws {
        let parent = BaseCoordinator(navigationController: UINavigationController())
        let child = BaseCoordinator(navigationController: UINavigationController())

        parent.addChild(child)
        parent.addChild(child)

        #expect(parent.children.count == 1)
        #expect(parent.children.contains(where: { ObjectIdentifier($0) == ObjectIdentifier(child) }))
        let linkedParent = try #require(child.parent)

        #expect(child.parent != nil)
        #expect(ObjectIdentifier(linkedParent) == ObjectIdentifier(parent))
    }

    @Test("Removing a child releases it and clears the parent link")
    func removeChildReleasesAndClearsParent() {
        let parent = BaseCoordinator(navigationController: UINavigationController())
        let child = BaseCoordinator(navigationController: UINavigationController())

        parent.addChild(child)
        parent.removeChild(child)

        #expect(parent.children.isEmpty)
        #expect(child.parent == nil)
    }
}

@MainActor
@Suite("Coordinator navigation")
struct CoordinatorNavigationTests {
    @Test("Setting root configures the navigation stack and bar visibility")
    func setRootConfiguresNavigationStack() {
        let navigationController = NavigationControllerSpy()
        let coordinator = BaseCoordinator(navigationController: navigationController)
        let rootViewController = UIViewController()

        coordinator.setRoot(rootViewController, animated: true, hideNavigationBar: true)

        #expect(navigationController.navigationBarHiddenCalls.count == 1)
        #expect(navigationController.navigationBarHiddenCalls.first?.isHidden == true)
        #expect(navigationController.navigationBarHiddenCalls.first?.animated == false)
        #expect(navigationController.setViewControllersCalls.count == 1)
        #expect(navigationController.setViewControllersCalls.first?.viewControllers.count == 1)
        #expect(navigationController.setViewControllersCalls.first?.viewControllers.first === rootViewController)
        #expect(navigationController.setViewControllersCalls.first?.animated == true)
    }

    @Test("Push forwards the view controller to the navigation controller")
    func pushForwardsToNavigationController() {
        let navigationController = NavigationControllerSpy()
        let coordinator = BaseCoordinator(navigationController: navigationController)
        let detailViewController = UIViewController()

        coordinator.push(detailViewController, animated: false)

        #expect(navigationController.pushCalls.count == 1)
        #expect(navigationController.pushCalls.first?.viewController === detailViewController)
        #expect(navigationController.pushCalls.first?.animated == false)
    }

    @Test("Pop returns the navigation controller result")
    func popReturnsNavigationControllerResult() {
        let navigationController = NavigationControllerSpy()
        let coordinator = BaseCoordinator(navigationController: navigationController)
        let poppedViewController = UIViewController()
        navigationController.popResult = poppedViewController

        let result = coordinator.pop(animated: false)

        #expect(result === poppedViewController)
        #expect(navigationController.popAnimatedValues == [false])
    }

    @Test("Present uses the top-most presenter in the chain")
    func presentUsesTopMostPresenter() {
        let navigationController = NavigationControllerSpy()
        let rootPresenter = PresentationHostViewControllerSpy()
        let topPresenter = PresentationHostViewControllerSpy()
        let modal = UIViewController()

        rootPresenter.stubPresentedViewController = topPresenter
        navigationController.stubVisibleViewController = rootPresenter

        let coordinator = BaseCoordinator(navigationController: navigationController)
        coordinator.present(modal, animated: false)

        #expect(rootPresenter.presentCalls.isEmpty)
        #expect(topPresenter.presentCalls.count == 1)
        #expect(topPresenter.presentCalls.first?.viewController === modal)
        #expect(topPresenter.presentCalls.first?.animated == false)
    }

    @Test("Dismiss uses the top-most presenter in the chain")
    func dismissUsesTopMostPresenter() {
        let navigationController = NavigationControllerSpy()
        let rootPresenter = PresentationHostViewControllerSpy()
        let topPresenter = PresentationHostViewControllerSpy()

        rootPresenter.stubPresentedViewController = topPresenter
        navigationController.stubVisibleViewController = rootPresenter

        let coordinator = BaseCoordinator(navigationController: navigationController)
        coordinator.dismiss(animated: false)

        #expect(rootPresenter.dismissAnimatedValues.isEmpty)
        #expect(topPresenter.dismissAnimatedValues == [false])
    }
}

@MainActor
@Suite("Feature coordinator")
struct FeatureCoordinatorTests {
    @Test("Finishing with output forwards the result and removes the child")
    func finishWithOutputForwardsResultAndRemovesChild() {
        let parent = BaseCoordinator(navigationController: UINavigationController())
        var receivedOutput: Int?
        let child = TestFeatureCoordinator<Int>(
            navigationController: UINavigationController(),
            onFinish: { output in
                receivedOutput = output
            }
        )

        parent.addChild(child)
        child.finish(with: 42)

        #expect(receivedOutput == 42)
        #expect(parent.children.isEmpty)
        #expect(child.parent == nil)
    }

    @Test("Void finish uses the convenience overload")
    func finishVoidUsesConvenienceOverload() {
        var didFinish = false
        let coordinator = TestFeatureCoordinator<Void>(
            navigationController: UINavigationController(),
            onFinish: { _ in
                didFinish = true
            }
        )

        coordinator.finish()

        #expect(didFinish)
    }
}

@MainActor
@Suite("App coordinator")
struct AppCoordinatorTests {
    @Test("Starting sets the window root and runs the app flow")
    func startSetsRootAndRunsAppFlow() async {
        let window = UIWindow()
        let navigationController = UINavigationController()
        let coordinator = TestAppCoordinator(
            window: window,
            navigationController: navigationController
        )

        await coordinator.start()

        #expect(window.rootViewController === navigationController)
        #expect(coordinator.didStartAppFlow)
    }
}

@MainActor
private final class TestFeatureCoordinator<Output>: FeatureCoordinator<Output> {}

@MainActor
private final class TestAppCoordinator: AppCoordinator {
    private(set) var didStartAppFlow = false

    override func startAppFlow() async {
        didStartAppFlow = true
    }
}

@MainActor
private final class NavigationControllerSpy: UINavigationController {
    struct NavigationBarHiddenCall {
        let isHidden: Bool
        let animated: Bool
    }

    struct SetViewControllersCall {
        let viewControllers: [UIViewController]
        let animated: Bool
    }

    struct PushCall {
        let viewController: UIViewController
        let animated: Bool
    }

    var navigationBarHiddenCalls: [NavigationBarHiddenCall] = []
    var setViewControllersCalls: [SetViewControllersCall] = []
    var pushCalls: [PushCall] = []
    var popAnimatedValues: [Bool] = []
    var popResult: UIViewController?
    var stubVisibleViewController: UIViewController?

    override var visibleViewController: UIViewController? {
        stubVisibleViewController
    }

    override func setNavigationBarHidden(_ hidden: Bool, animated: Bool) {
        navigationBarHiddenCalls.append(
            NavigationBarHiddenCall(
                isHidden: hidden,
                animated: animated
            )
        )
    }

    override func setViewControllers(_ viewControllers: [UIViewController], animated: Bool) {
        setViewControllersCalls.append(
            SetViewControllersCall(
                viewControllers: viewControllers,
                animated: animated
            )
        )
    }

    override func pushViewController(_ viewController: UIViewController, animated: Bool) {
        pushCalls.append(
            PushCall(
                viewController: viewController,
                animated: animated
            )
        )
    }

    override func popViewController(animated: Bool) -> UIViewController? {
        popAnimatedValues.append(animated)
        return popResult
    }
}

@MainActor
private final class PresentationHostViewControllerSpy: UIViewController {
    struct PresentCall {
        let viewController: UIViewController
        let animated: Bool
    }

    var presentCalls: [PresentCall] = []
    var dismissAnimatedValues: [Bool] = []
    var stubPresentedViewController: UIViewController?

    override var presentedViewController: UIViewController? {
        stubPresentedViewController
    }

    override func present(
        _ viewControllerToPresent: UIViewController,
        animated flag: Bool,
        completion: (() -> Void)? = nil
    ) {
        presentCalls.append(
            PresentCall(
                viewController: viewControllerToPresent,
                animated: flag
            )
        )
        completion?()
    }

    override func dismiss(animated flag: Bool, completion: (() -> Void)? = nil) {
        dismissAnimatedValues.append(flag)
        completion?()
    }
}
