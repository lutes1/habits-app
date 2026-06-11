// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "CommonUI",
    platforms: [
        .iOS(.v17),
        .watchOS(.v10),
        .macOS(.v14)
    ],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "CommonUI",
            targets: ["CommonUI"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/nikstar/VariableBlur", branch: "main"),
        .package(url: "https://github.com/costachung/neumorphic", branch: "master"),
        .package(path: "Domain"),
        .package(path: "Shared"),
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "CommonUI",
            dependencies: [
                .product(
                    name: "VariableBlur",
                    package: "VariableBlur",
                    condition: .when(platforms: [.iOS, .macOS])
                ),
                .product(
                    name: "Neumorphic",
                    package: "neumorphic",
                    condition: .when(platforms: [.iOS, .macOS])
                ),
                .product(name: "Domain", package: "Domain"),
                .product(name: "Shared", package: "Shared"),
            ]
        ),
        .testTarget(
            name: "CommonUITests",
            dependencies: [
                "CommonUI",
                .product(name: "VariableBlur", package: "VariableBlur"),
                .product(name: "Neumorphic", package: "neumorphic"),
            ],
            swiftSettings: [
                .defaultIsolation(MainActor.self)
            ]
        ),
    ]
)
