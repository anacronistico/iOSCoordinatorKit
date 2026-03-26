# CoordinatorKit

`CoordinatorKit` is a lightweight Swift Package for building UIKit navigation flows with the coordinator pattern.

The package is designed to be:

- UIKit-first
- compatible with Swift 6
- aligned with Swift Concurrency
- easy to extend with feature-specific coordinators

## Goals

The package provides a minimal but solid foundation for:

- app-level navigation bootstrap
- feature flow orchestration
- child coordinator lifecycle management
- safe UIKit navigation on the main actor

## Requirements

- iOS 15+
- Swift 6
- UIKit

## Architecture

The package currently exposes four main building blocks.

### `Coordinator`

[`Sources/CoordinatorKit/Coordinator.swift`](Sources/CoordinatorKit/Coordinator.swift)

The base protocol that defines:

- the navigation controller used by the flow
- parent and child coordinator relationships
- the async `start()` entry point
- the core navigation APIs:
  - `setRoot`
  - `push`
  - `pop`
  - `present`
  - `dismiss`

The whole protocol is marked with `@MainActor` because all UIKit navigation must run on the main actor.

### `BaseCoordinator`

[`Sources/CoordinatorKit/BaseCoordinator.swift`](Sources/CoordinatorKit/BaseCoordinator.swift)

`BaseCoordinator` is the default implementation of `Coordinator`.

It provides:

- storage for child coordinators
- parent-child linking
- child cleanup through `removeChild(_:)`
- default UIKit navigation behavior
- safe top-most presenter resolution for modal presentation

Use this class as the starting point for most custom coordinators.

### `AppCoordinator`

[`Sources/CoordinatorKit/AppCoordinator.swift`](Sources/CoordinatorKit/AppCoordinator.swift)

`AppCoordinator` is the entry point for the whole application flow.

It owns:

- the main `UIWindow`
- the root `UINavigationController`

Its `start()` implementation:

1. sets the navigation controller as the window root
2. makes the window visible
3. forwards execution to `startAppFlow()`

Override `startAppFlow()` to define the initial app route.

### `FeatureCoordinator`

[`Sources/CoordinatorKit/FeatureCoordinator.swift`](Sources/CoordinatorKit/FeatureCoordinator.swift)

`FeatureCoordinator<Output>` is a generic base class for isolated feature flows.

It adds:

- a typed `Output`
- an `onFinish` callback
- a `finish(with:)` method

This makes it easier to build reusable flows that can report back a result to their parent coordinator.

## Navigation API

The package currently standardizes the following navigation operations:

- `setRoot(_:animated:hideNavigationBar:)`
- `push(_:animated:)`
- `pop(animated:)`
- `present(_:animated:completion:)`
- `dismiss(animated:completion:)`

These operations are intentionally simple and UIKit-oriented.

## Concurrency Model

The package follows a strict UIKit rule:

- navigation and coordinator state mutations happen on the main actor

For this reason:

- the protocol and base classes are annotated with `@MainActor`
- `start()` is async to allow future asynchronous bootstrapping
- navigation methods are invoked directly on the main actor instead of wrapping UIKit calls in ad-hoc `Task {}` blocks

This approach keeps the API explicit, predictable, and aligned with Swift 6 isolation rules.

## Example

```swift
import UIKit
import CoordinatorKit

@MainActor
final class MainAppCoordinator: AppCoordinator {
    override func startAppFlow() async {
        let homeViewController = UIViewController()
        homeViewController.view.backgroundColor = .systemBackground
        homeViewController.title = "Home"

        setRoot(homeViewController, animated: false, hideNavigationBar: false)
    }
}
```

For a minimal consumer app structure, see [`Examples/CoordinatorKitExampleApp`](Examples/CoordinatorKitExampleApp).

Example bootstrap from a scene delegate:

```swift
import UIKit
import CoordinatorKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private var appCoordinator: MainAppCoordinator?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let window = UIWindow(windowScene: windowScene)
        let coordinator = MainAppCoordinator(window: window)

        self.window = window
        self.appCoordinator = coordinator

        Task { @MainActor in
            await coordinator.start()
        }
    }
}
```

Example of a parent coordinator starting a feature flow and handling a typed output:

```swift
import UIKit
import CoordinatorKit

enum LoginResult {
    case authenticated(userID: String)
    case cancelled
}

@MainActor
final class MainAppCoordinator: AppCoordinator {
    override func startAppFlow() async {
        await showLogin()
    }

    private func showLogin() async {
        let loginCoordinator = LoginCoordinator(
            navigationController: navigationController,
            onFinish: { [weak self] result in
                guard let self else { return }

                switch result {
                case .authenticated:
                    let homeViewController = UIViewController()
                    homeViewController.view.backgroundColor = .systemBackground
                    homeViewController.title = "Home"
                    self.setRoot(homeViewController, animated: true)

                case .cancelled:
                    break
                }
            }
        )

        addChild(loginCoordinator)
        await loginCoordinator.start()
    }
}

@MainActor
final class LoginCoordinator: FeatureCoordinator<LoginResult> {
    override func start() async {
        let loginViewController = UIViewController()
        loginViewController.view.backgroundColor = .systemBackground
        loginViewController.title = "Login"
        setRoot(loginViewController, animated: false)
    }

    func completeLogin(userID: String) {
        finish(with: .authenticated(userID: userID))
    }

    func cancel() {
        finish(with: .cancelled)
    }
}
```

`finish(with:)` triggers the `onFinish` callback and removes the feature coordinator from its parent, so the parent coordinator remains the owner of flow transitions without leaking finished child coordinators.

## Extending the Package

Suggested future additions:

- completion-aware `push` and `present` flows
- support for modal coordinator stacks
- route enums for feature navigation
- factories/builders for `UIViewController` creation
- test doubles for navigation verification

## Current Limitations

- no route abstraction yet
- no built-in factory/builder layer
- no testing utilities for navigation assertions
- no opinionated dependency injection model

The current package is intentionally minimal so the coordinator foundation stays small and easy to evolve.
