// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ProgPlayer",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/apple/swift-testing.git", exact: "0.99.0"),
    ],
    targets: [
        .executableTarget(name: "ProgPlayer", path: "Sources/ProgPlayer"),
        .testTarget(
            name: "ProgPlayerTests",
            dependencies: [
                "ProgPlayer",
                .product(name: "Testing", package: "swift-testing"),
            ],
            path: "Tests/ProgPlayerTests"
        ),
    ]
)
