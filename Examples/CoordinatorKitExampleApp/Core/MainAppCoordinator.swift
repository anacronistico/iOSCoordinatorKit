import CoordinatorKit
import UIKit

enum LoginResult {
    case authenticated(username: String)
    case cancelled
}

enum HomeResult {
    case logout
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
                case .authenticated(let username):
                    showHome(for: username)

                case .cancelled:
                    showLoginCancelledState()
                }
            }
        )

        addChild(loginCoordinator)
        await loginCoordinator.start()
    }

    private func showHome(for username: String) {
        let homeCoordinator = HomeCoordinator(
            navigationController: navigationController,
            username: username,
            onFinish: { [weak self] result in
                guard let self else { return }

                switch result {
                case .logout:
                    Task { @MainActor in
                        await self.showLogin()
                    }
                }
            }
        )

        addChild(homeCoordinator)
        Task { @MainActor in
            await homeCoordinator.start()
        }
    }

    private func showLoginCancelledState() {
        let alertController = UIAlertController(
            title: "Login cancelled",
            message: "The login flow was cancelled.",
            preferredStyle: .alert
        )
        alertController.addAction(
            UIAlertAction(title: "OK", style: .default) { [weak self] _ in
                guard let self else { return }

                Task { @MainActor in
                    await self.showLogin()
                }
            }
        )
        navigationController.present(alertController, animated: true)
    }
}
