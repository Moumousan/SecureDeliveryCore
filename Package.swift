// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.


import PackageDescription

let package = Package(
    name: "SecureDeliveryCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "SecureDeliveryCore",
            targets: ["SecureDeliveryCore"]
        )
    ],
    targets: [
        .target(
            name: "SecureDeliveryCore",
            path: "Sources/SecureDeliveryCore"
        ),
        .testTarget(
            name: "SecureDeliveryCoreTests",
            dependencies: ["SecureDeliveryCore"]
        )
    ]
)
