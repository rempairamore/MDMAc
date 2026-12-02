// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "MDMAc",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(name: "MDMAc", path: "Sources/MDMAc"),
        // Quick Look extension (space bar preview in Finder), embedded by scripts/build.sh
        .executableTarget(name: "MDMAcQuickLook", path: "Sources/MDMAcQuickLook"),
    ]
)
