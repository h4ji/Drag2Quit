// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Drag2Quit",
    defaultLocalization: "en",
    platforms: [.macOS(.v14)],
    targets: [
        .binaryTarget(
            name: "Sparkle",
            url: "https://github.com/sparkle-project/Sparkle/releases/download/2.11.0/Sparkle-for-Swift-Package-Manager.zip",
            checksum: "f5328479d1cc4474e22ee872b4bba05f1db736490aedf9edfa50cf07f98a6c15"
        ),
        .executableTarget(name: "Drag2Quit", dependencies: ["Sparkle"], resources: [.process("Resources")]),
        .testTarget(name: "Drag2QuitTests", dependencies: ["Drag2Quit"])
    ]
)
