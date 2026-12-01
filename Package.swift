// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "Recede",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "Recede",
            path: "Sources/Recede",
            swiftSettings: [.swiftLanguageMode(.v5)]
        )
    ]
)
