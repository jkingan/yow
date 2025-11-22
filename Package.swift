// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "yow",
    platforms: [
        .macOS(.v10_15),
        .linux
    ],
    targets: [
        .executableTarget(
            name: "yow",
            path: ".",
            sources: ["yow.swift"]
        )
    ]
)
