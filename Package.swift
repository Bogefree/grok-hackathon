// swift-tools-version: 6.0
import Foundation
import PackageDescription

let plist = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .appendingPathComponent("Support/Info.plist")
    .path

let package = Package(
    name: "Mira",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "Mira",
            swiftSettings: [
                .swiftLanguageMode(.v5)
            ],
            linkerSettings: [
                .unsafeFlags([
                    "-Xlinker", "-sectcreate",
                    "-Xlinker", "__TEXT",
                    "-Xlinker", "__info_plist",
                    "-Xlinker", plist,
                ])
            ]
        )
    ]
)
