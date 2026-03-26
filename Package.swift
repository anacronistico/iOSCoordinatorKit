// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "CoordinatorKit",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "CoordinatorKit",
            targets: ["CoordinatorKit"]
        )
    ],
    targets: [
        .target(
            name: "CoordinatorKit"
        ),
        .testTarget(
            name: "CoordinatorKitTests",
            dependencies: ["CoordinatorKit"]
        )
    ],
    swiftLanguageModes: [.v6]
)
