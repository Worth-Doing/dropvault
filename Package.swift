// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "DropVault",
    platforms: [.macOS(.v14)],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "DropVault",
            path: "Sources/DropVault"
        )
    ]
)
