// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "projection",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [.library(name: "Projection", targets: ["Projection"])],
    dependencies: [
        .package(url: "https://github.com/rule-codes/angle", branch: "main"),
        .package(url: "https://github.com/rule-codes/direction", branch: "main"),
        .package(url: "https://github.com/rule-codes/numeric", branch: "main"),
        .package(url: "https://github.com/rule-codes/point", branch: "main"),
        .package(url: "https://github.com/rule-codes/trigonometry", branch: "main"),
        .package(url: "https://github.com/rule-codes/vector", branch: "main"),
    ],
    targets: [
        .target(
            name: "Projection",
            dependencies: [
                .product(name: "Angle", package: "angle"),
                .product(name: "Direction", package: "direction"),
                .product(name: "Point", package: "point"),
                .product(name: "Trigonometry", package: "trigonometry"),
                .product(name: "Vector", package: "vector"),
            ]
        ),
        .testTarget(
            name: "Projection Tests",
            dependencies: [
                .target(name: "Projection"),
                .product(name: "Numeric", package: "numeric"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
