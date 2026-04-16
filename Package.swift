// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "OSVault",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "OSVault", targets: ["OSVault"])
    ],
    targets: [
        .executableTarget(
            name: "OSVault",
            path: "Sources"
        )
    ]
)
