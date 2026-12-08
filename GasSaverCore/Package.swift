// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "GasSaverCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "GasSaverCore", targets: ["GasSaverCore"])],
    targets: [
        .target(name: "GasSaverCore"),
        .testTarget(name: "GasSaverCoreTests", dependencies: ["GasSaverCore"]),
    ]
)
