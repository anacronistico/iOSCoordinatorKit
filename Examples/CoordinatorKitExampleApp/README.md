# CoordinatorKit Example App

This example app is a small UIKit consumer of `CoordinatorKit`.

It is meant to show a few common coordinator patterns in one place:

- app bootstrap with `AppCoordinator`
- child feature flows with `FeatureCoordinator<Output>`
- typed outputs returned to parent coordinators
- `setRoot`, `push`, `pop`, `present`, and `dismiss`
- a modal child coordinator with its own navigation stack

## Flow Map

### App bootstrap

- `SceneDelegate` creates `MainAppCoordinator`
- `MainAppCoordinator.start()` attaches the root `UINavigationController` to the window
- `MainAppCoordinator` starts the login flow

### Login flow

- `MainAppCoordinator` creates `LoginCoordinator`
- `LoginCoordinator` sets `LoginViewController` as the navigation root
- `LoginCoordinator` finishes with `LoginResult`
- `.authenticated(username:)` starts the home flow
- `.cancelled` shows an alert and then recreates the login flow

### Home flow

- `MainAppCoordinator` creates `HomeCoordinator`
- `HomeCoordinator` sets `HomeViewController` as the navigation root
- tapping a row pushes a detail screen
- the detail screen exposes a `Close` action that triggers an explicit `pop(animated:)` from the coordinator
- tapping `Logout` finishes the home flow with `.logout`
- `MainAppCoordinator` receives `.logout` and restarts the login flow

### About modal flow

- `HomeCoordinator` creates `AboutCoordinator`
- `AboutCoordinator` presents a modal `UINavigationController`
- the modal root is an `About` screen
- `Show Details` pushes an `About` detail screen inside the modal stack
- both modal screens expose a close button
- `AboutCoordinator` dismisses the modal and finishes

## File Map

- `Core/AppDelegate.swift`
- `Core/SceneDelegate.swift`
- `Core/MainAppCoordinator.swift`
- `Features/Login/Coordinator/LoginCoordinator.swift`
- `Features/Login/Pages/LoginViewController.swift`
- `Features/Home/Coordinator/HomeCoordinator.swift`
- `Features/Home/Pages/HomeViewController.swift`
- `Features/Home/Pages/DetailViewController.swift`
- `Features/About/Coordinator/AboutCoordinator.swift`
- `Features/About/Pages/AboutViewController.swift`
- `Features/About/Pages/AboutDetailViewController.swift`

## How To Run

1. Open `CoordinatorKitExampleApp.xcodeproj` in Xcode.
2. Let Xcode resolve the local package dependency to the repository root.
3. Select an iOS simulator or device.
4. Build and run the `CoordinatorKitExampleApp` scheme.

The project points to `CoordinatorKit` as a local package dependency.
