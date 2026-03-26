import UIKit

@MainActor
final class AboutViewController: UIViewController {
    private let onDone: () -> Void
    private let onShowDetails: (String) -> Void

    init(
        onDone: @escaping () -> Void,
        onShowDetails: @escaping (String) -> Void
    ) {
        self.onDone = onDone
        self.onShowDetails = onShowDetails
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "About"
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(handleDone)
        )

        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "CoordinatorKit example flow"
        label.font = .preferredFont(forTextStyle: .title2)
        label.textAlignment = .center
        label.numberOfLines = 0

        var configuration = UIButton.Configuration.filled()
        configuration.title = "Show Details"

        let button = UIButton(configuration: configuration)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addAction(UIAction { [weak self] _ in
            self?.onShowDetails("About Details")
        }, for: .touchUpInside)

        let stackView = UIStackView(arrangedSubviews: [label, button])
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 20

        view.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    @objc
    private func handleDone() {
        onDone()
    }
}
