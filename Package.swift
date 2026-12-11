// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "NativeMouseMover",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "NativeMouseMover", targets: ["NativeMouseMover"]),
        .executable(name: "CoreTests", targets: ["CoreTests"])
    ],
    targets: [
        .target(name: "MouseMoverCore"),
        .executableTarget(
            name: "NativeMouseMover",
            dependencies: ["MouseMoverCore"]
        ),
        .executableTarget(
            name: "CoreTests",
            dependencies: ["MouseMoverCore"],
            path: "Tests/MouseMoverCoreTests"
        )
    ]
)
