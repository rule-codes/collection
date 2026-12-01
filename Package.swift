// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "collection",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "Collection TaggedCollection Test Support",
            targets: ["Collection TaggedCollection Test Support"]
        ),
        .library(name: "Collection", targets: ["Collection"]),

        .library(
            name: "Collection Foundation Integration",
            targets: ["Collection Foundation Integration"]
        ),
        .library(name: "Collection Test Support", targets: ["Collection Test Support"]),
    ],
    traits: [
        .trait(name: "TaggedCollection", description: "TaggedCollection integration"),
        .trait(name: "Search", description: "Pattern search integration"),
        .trait(name: "Repetition", description: "Bounded execution integration"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/repetition", branch: "main"),
        .package(url: "https://github.com/rule-codes/predicate", branch: "main"),
        .package(url: "https://github.com/rule-codes/search", branch: "main"),

        .package(url: "https://github.com/rule-codes/ownership", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/iterator",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/sequence",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ordinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/order",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/property",
            branch: "main"
        ),
    ],
    targets: [
        .testTarget(
            name: "Absorbed swift-tagged-collection Tests",
            dependencies: [
                .product(name: "Index", package: "index"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
                .target(name: "Collection", condition: .when(traits: ["TaggedCollection"])),
            ],
            path: "Tests/Absorbed swift-tagged-collection Tests"
        ),
        .target(
            name: "Collection TaggedCollection Test Support",
            dependencies: [
                .target(name: "Collection", condition: .when(traits: ["TaggedCollection"]))
            ],
            path: "Tests/Collection TaggedCollection Test Support"
        ),
        .testTarget(
            name: "Collection Selection Tests",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Predicate", package: "predicate"),
                .product(name: "Repetition", package: "repetition"),
                .target(name: "Collection"),
                .product(name: "Search", package: "search"),
            ]
        ),
        .target(
            name: "Collection",
            dependencies: [
                .product(name: "Repetition", package: "repetition"),
                .product(name: "Search", package: "search"),
                .product(name: "Predicate", package: "predicate"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Order", package: "order"),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Property", package: "property"),
            ],
            path: "Sources/Collection"
        ),

        .target(
            name: "Collection Foundation Integration",
            dependencies: [
                .target(name: "Collection")
            ],
            path: "Sources/Collection Foundation Integration"
        ),
        .target(
            name: "Collection Test Support",
            dependencies: [
                .target(name: "Collection"),
                .product(name: "Index", package: "index"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Collection Tests",
            dependencies: [
                .target(name: "Collection"),
                .target(name: "Collection Test Support"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Collection Tests"
        ),
        .testTarget(
            name: "Consolidated Collection Property Tests",
            dependencies: [
                .product(name: "Tagged", package: "tagged"),

                .target(name: "Collection"),
                .product(name: "Order", package: "order"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Property", package: "property"),
                .product(name: "Iterator", package: "iterator"),
            ],
            path: "Tests/Consolidated swift-collection-property"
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
