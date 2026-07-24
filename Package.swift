// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "LuodongWallpaper",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "LuodongWallpaper",
            targets: ["LuodongWallpaper"]
        )
    ],
    targets: [
        .executableTarget(
            name: "LuodongWallpaper",
            path: "Sources/LuodongWallpaper",
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "LuodongWallpaperTests",
            dependencies: ["LuodongWallpaper"],
            path: "Tests/LuodongWallpaperTests"
        )
    ]
)
