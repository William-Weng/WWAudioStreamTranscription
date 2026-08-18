// swift-tools-version: 5.10
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "WWAudioStreamTranscription",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(name: "WWAudioStreamTranscription", targets: ["WWAudioStreamTranscription"]),
    ],
    targets: [
        .target(name: "WWAudioStreamTranscription", resources: [.copy("Privacy")]),
    ],
    swiftLanguageVersions: [
        .v5
    ]
)
