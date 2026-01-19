// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "ThreeFingerMiddle",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "ThreeFingerMiddle", targets: ["ThreeFingerMiddle"])
    ],
    targets: [
        .executableTarget(
            name: "ThreeFingerMiddle",
            path: "ThreeFingerMiddle",
            exclude: ["Info.plist", "ThreeFingerMiddle.entitlements"],
            sources: [
                "ThreeFingerMiddleApp.swift",
                "MenuBarView.swift",
                "MultitouchManager.swift",
                "GestureDetector.swift",
                "MiddleClickEmitter.swift",
                "LaunchAtLoginManager.swift",
                "PermissionManager.swift"
            ],
            swiftSettings: [
                .unsafeFlags([
                    "-import-objc-header", "ThreeFingerMiddle/MultitouchBridge.h",
                    "-F/System/Library/PrivateFrameworks"
                ])
            ],
            linkerSettings: [
                .unsafeFlags([
                    "-F/System/Library/PrivateFrameworks",
                    "-framework", "MultitouchSupport"
                ])
            ]
        )
    ]
)
