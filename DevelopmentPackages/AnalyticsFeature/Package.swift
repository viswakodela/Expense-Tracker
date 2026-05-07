// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "AnalyticsFeature",
    platforms: [.iOS(.v18)],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "AnalyticsFeature",
            targets: ["AnalyticsFeature"]
        ),
    ],
//    dependencies: [.package(url: "https://github.com/viswakodela/MobileDesignSystem.git", branch: "main")],
    dependencies: [.package(path: "../../../MobileDesignSystem")],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "AnalyticsFeature",
            dependencies: [
                .product(name: "MobileDesignSystem", package: "MobileDesignSystem")
            ]
        ),
        .testTarget(
            name: "AnalyticsFeatureTests",
            dependencies: ["AnalyticsFeature"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
