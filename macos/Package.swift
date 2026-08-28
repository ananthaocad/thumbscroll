// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "ThumbScrollCore",
    platforms: [.macOS(.v12)],
    products: [
        .library(name: "ThumbScrollCore", targets: ["ThumbScrollCore"])
    ],
    targets: [
        .target(name: "ThumbScrollCore"),
        .testTarget(name: "ThumbScrollCoreTests", dependencies: ["ThumbScrollCore"]),
    ]
)
