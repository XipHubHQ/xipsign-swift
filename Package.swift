// swift-tools-version:6.0

import PackageDescription

// What the generator writes into Sources/XipSignSDK is scripts/generate.sh's; Package.swift is the
// SDK's own.
let package = Package(
    name: "XipSignSDK",
    platforms: [
        .iOS(.v13),
        .macOS(.v10_15),
        .tvOS(.v13),
        .watchOS(.v6),
    ],
    products: [
        .library(name: "XipSignSDK", targets: ["XipSignSDK"]),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-crypto.git", "1.0.0" ..< "6.0.0"),
    ],
    targets: [
        .target(
            name: "XipSignSDK",
            dependencies: [.product(name: "Crypto", package: "swift-crypto")],
            path: "Sources/XipSignSDK"
        ),
        .testTarget(
            name: "XipSignSDKTests",
            dependencies: ["XipSignSDK", .product(name: "Crypto", package: "swift-crypto")],
            path: "Tests/XipSignSDKTests"
        ),
    ],
    swiftLanguageModes: [.v6]
)
