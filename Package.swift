// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "FocusLoop",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "FocusLoop", targets: ["FocusLoop"]),
        .library(name: "FocusLoopCore", targets: ["FocusLoopCore"])
    ],
    targets: [
        .target(
            name: "FocusLoopCore",
            path: "Sources/FocusLoopCore"
        ),
        .executableTarget(
            name: "FocusLoop",
            dependencies: ["FocusLoopCore"],
            path: "Sources/FocusLoop"
        ),
        .testTarget(
            name: "FocusLoopTests",
            dependencies: ["FocusLoopCore"],
            path: "Tests/FocusLoopTests"
        )
    ]
)

