import UIKit

@MainActor
final class LoginViewController: UIViewController {
    private let onLogin: (String) -> Void
    private let onCancel: () -> Void

    private let usernameField: UITextField = {
        let textField = UITextField()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.borderStyle = .roundedRect
        textField.placeholder = "Username"
        textField.autocapitalizationType = .none
        return textField
    }()

    private lazy var loginButton: UIButton = {
        var configuration = UIButton.Configuration.filled()
        configuration.title = "Continue"

        let button = UIButton(configuration: configuration)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addAction(UIAction { [weak self] _ in
            self?.handleLogin()
        }, for: .touchUpInside)
        return button
    }()

    private lazy var cancelButton: UIButton = {
        var configuration = UIButton.Configuration.plain()
        configuration.title = "Cancel"

        let button = UIButton(configuration: configuration)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addAction(UIAction { [weak self] _ in
            self?.onCancel()
        }, for: .touchUpInside)
        return button
    }()

    init(
        onLogin: @escaping (String) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.onLogin = onLogin
        self.onCancel = onCancel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Login"

        let stackView = UIStackView(arrangedSubviews: [
            usernameField,
            loginButton,
            cancelButton
        ])
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 16

        view.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func handleLogin() {
        let username = usernameField.text?.trimmingCharacters(in: .whitespacesAndNewlines)

        guard let username, username.isEmpty == false else {
            usernameField.becomeFirstResponder()
            return
        }

        onLogin(username)
    }
}
