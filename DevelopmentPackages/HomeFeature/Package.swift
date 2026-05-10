// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "HomeFeature",
    platforms: [.iOS(.v18)],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "HomeFeature",
            targets: ["HomeFeature"]
        ),
    ],
//    dependencies: [.package(url: "https://github.com/viswakodela/MobileDesignSystem.git", branch: "main")],
    dependencies: [
        // .package(url: "https://github.com/viswakodela/MobileDesignSystem.git", branch: "main"),
        .package(name: "MobileDesignSystem", path: "../../../MobileDesignSystem"),
        .package(name: "ExpenseTrackerCore", path: "../ExpenseTrackerCore"),
        .package(name: "Utilities", path: "../Utilities"),
        .package(name: "CoreNavigation", path: "../CoreNavigation"),
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "HomeFeature",
            dependencies: [
                .product(name: "MobileDesignSystem", package: "MobileDesignSystem"),
                .product(name: "ExpenseTrackerCore", package: "ExpenseTrackerCore"),
                .product(name: "Utilities", package: "Utilities"),
                .product(name: "CoreNavigation", package: "CoreNavigation")
            ]
        ),
        .testTarget(
            name: "HomeFeatureTests",
            dependencies: ["HomeFeature"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
