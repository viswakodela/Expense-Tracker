// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "ExpenseTrackerCore",
    platforms: [.iOS(.v18)],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "ExpenseTrackerCore",
            targets: ["ExpenseTrackerCore"]
        ),
    ],
    dependencies: [
        .package(name: "Utilities", path: "../DevelopmentPackages/Utilities")
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "ExpenseTrackerCore",
            dependencies: [
                .product(name: "Utilities", package: "Utilities")
            ]
        ),
        .testTarget(
            name: "ExpenseTrackerCoreTests",
            dependencies: ["ExpenseTrackerCore"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
