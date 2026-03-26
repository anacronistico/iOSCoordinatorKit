import UIKit

@MainActor
open class FeatureCoordinator<Output>: BaseCoordinator {
    public typealias Completion = @MainActor (Output) -> Void

    public var onFinish: Completion?

    public init(
        navigationController: UINavigationController,
        onFinish: Completion? = nil
    ) {
        self.onFinish = onFinish
        super.init(navigationController: navigationController)
    }

    open func finish(with output: Output) {
        onFinish?(output)
        parent?.removeChild(self)
    }

    open func finish() where Output == Void {
        finish(with: ())
    }
}
