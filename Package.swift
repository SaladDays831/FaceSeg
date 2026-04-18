// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "FaceSeg",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "FaceSeg",
            targets: ["FaceSeg"]),
    ],
    targets: [
        .target(
            name: "FaceSeg",
            swiftSettings: [
                .swiftLanguageMode(.v6),
                .enableUpcomingFeature("NonisolatedNonsendingByDefault")
            ]),
        .testTarget(
            name: "FaceSegTests",
            dependencies: ["FaceSeg"],
            swiftSettings: [
                .swiftLanguageMode(.v6),
                .enableUpcomingFeature("NonisolatedNonsendingByDefault")
            ]),
    ]
)
