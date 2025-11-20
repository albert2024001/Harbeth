

// swift-tools-version: 5.7

import PackageDescription

let package = Package(
    name: "Harbeth",
    platforms: [
        .iOS(.v15),
    ],
    products: [
        .library(name: "Harbeth", targets: ["Harbeth"]),
    ],
    targets: [
        .target(
            name: "Harbeth",
            path: "Sources",
            resources: [
                .process("Sources") // Import .metal file.
            ]
        ),
    ],
    swiftLanguageVersions: [.v5]
)
