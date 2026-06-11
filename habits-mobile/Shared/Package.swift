// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Shared",
    platforms: [
        .iOS(.v17),
        .watchOS(.v10),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "Shared",
            targets: ["Shared"]),
    ],
    dependencies: [
        .package(url: "https://github.com/Swinject/Swinject", .upToNextMajor(from: "2.8.4")),
        .package(url: "https://github.com/Swinject/SwinjectAutoregistration", .upToNextMajor(from: "2.8.3")),
        .package(url: "https://github.com/lutes1/PublicInitialiserMacro", branch: "main"),
    ],
    targets: [
        .target(
            name: "Shared",
            dependencies: [
                .product(name: "Swinject", package: "Swinject"),
                .product(name: "SwinjectAutoregistration", package: "SwinjectAutoregistration"),
                .product(name: "PublicInitialiserMacro", package: "PublicInitialiserMacro"),
            ]
        ),
        .testTarget(
            name: "SharedTests",
            dependencies: ["Shared"]),
    ]
)
