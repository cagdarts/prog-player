// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ProgRadio",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/apple/swift-testing.git", exact: "0.99.0"),
    ],
    targets: [
        .executableTarget(name: "ProgRadio", path: "Sources/ProgRadio"),
        .testTarget(
            name: "ProgRadioTests",
            dependencies: [
                "ProgRadio",
                .product(name: "Testing", package: "swift-testing"),
            ],
            path: "Tests/ProgRadioTests"
        ),
    ]
)
