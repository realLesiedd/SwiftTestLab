// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "QuartzHarbor",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "QuartzHarbor", targets: ["QuartzHarbor"])
    ],
    targets: [
        .executableTarget(name: "QuartzHarbor")
    ]
)
