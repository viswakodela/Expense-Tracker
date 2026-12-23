// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "SearchFeature",
    platforms: [.iOS(.v18)],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "SearchFeature",
            targets: ["SearchFeature"]
        ),
    ],
    dependencies: [
        .package(path: "../../../MobileDesignSystem"),
        .package(path: "../ExpenseTrackerCore"),
        .package(path: "../CoreNavigation"),
        .package(path: "../Utilities"),
    ],
    targets: [
        .target(
            name: "SearchFeature",
            dependencies: [
                .product(name: "MobileDesignSystem", package: "MobileDesignSystem"),
                "ExpenseTrackerCore",
                "CoreNavigation",
                "Utilities",
            ]
        ),
        .testTarget(
            name: "SearchFeatureTests",
            dependencies: ["SearchFeature"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
