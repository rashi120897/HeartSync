// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "SampleAppiOSModules",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(name: "Core", targets: ["Core"]),
        .library(name: "Networking", targets: ["Networking"]),
        .library(name: "Persistence", targets: ["Persistence"]),
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
        .library(name: "FeatureHome", targets: ["FeatureHome"]),
        .library(name: "FeatureSettings", targets: ["FeatureSettings"]),
        .library(name: "FeatureBrowse", targets: ["FeatureBrowse"]),
        .library(name: "FeatureDiscover", targets: ["FeatureDiscover"]),
    ],
    targets: [
        .target(name: "Core"),
        .target(
            name: "Networking",
            dependencies: ["Core"]
        ),
        .target(
            name: "Persistence",
            dependencies: ["Core"]
        ),
        .target(
            name: "DesignSystem",
            resources: [
                .process("Resources")
            ]
        ),
        .target(
            name: "FeatureHome",
            dependencies: ["Core", "DesignSystem"]
        ),
        .target(
            name: "FeatureSettings",
            dependencies: ["Core", "DesignSystem"]
        ),
        .target(
            name: "FeatureBrowse",
            dependencies: ["Core", "DesignSystem"]
        ),
        .target(
            name: "FeatureDiscover",
            dependencies: ["Core", "DesignSystem"]
        ),
        .testTarget(
            name: "CoreTests",
            dependencies: ["Core"]
        ),
        .testTarget(
            name: "NetworkingTests",
            dependencies: ["Networking", "Core"]
        ),
        .testTarget(
            name: "PersistenceTests",
            dependencies: ["Persistence", "Core"]
        ),
        .testTarget(
            name: "DesignSystemTests",
            dependencies: ["DesignSystem"]
        ),
        .testTarget(
            name: "FeatureHomeTests",
            dependencies: ["FeatureHome", "Core"]
        ),
        .testTarget(
            name: "FeatureSettingsTests",
            dependencies: ["FeatureSettings", "Core"]
        ),
        .testTarget(
            name: "FeatureBrowseTests",
            dependencies: ["FeatureBrowse", "Core"]
        ),
        .testTarget(
            name: "FeatureDiscoverTests",
            dependencies: ["FeatureDiscover", "Core"]
        ),
    ]
)
