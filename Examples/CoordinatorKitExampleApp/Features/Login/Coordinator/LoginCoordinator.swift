import CoordinatorKit
import UIKit

@MainActor
final class LoginCoordinator: FeatureCoordinator<LoginResult> {
    override func start() async {
        let loginViewController = LoginViewController(
            onLogin: { [weak self] username in
                self?.finish(with: .authenticated(username: username))
            },
            onCancel: { [weak self] in
                self?.finish(with: .cancelled)
            }
        )

        setRoot(loginViewController, animated: false, hideNavigationBar: false)
    }
}
