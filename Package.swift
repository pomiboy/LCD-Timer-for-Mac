// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LCDTimer",
    platforms: [.macOS(.v15)],
    targets: [
        .executableTarget(
            name: "LCDTimer",
            path: "Sources/LCDTimer",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "LCDTimerTests",
            dependencies: ["LCDTimer"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
    ]
)
