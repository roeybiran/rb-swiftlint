// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "rb-swiftlint",
  platforms: [.macOS(.v13)],
  products: [
    .plugin(name: "RBLint", targets: ["RBLint"]),
    .plugin(name: "RBFormat", targets: ["RBFormat"]),
  ],
  targets: [
    .plugin(
      name: "RBLint",
      capability: .buildTool(),
      dependencies: ["SwiftLintBinary", "swiftformat"],
    ),
    .plugin(
      name: "RBFormat",
      capability: .command(
        intent: .custom(
          verb: "rb-format",
          description: "Formats the Swift files in the enclosing git repository",
        )
      ),
      dependencies: ["swiftformat"],
    ),
    .binaryTarget(
      name: "SwiftLintBinary",
      url: "https://github.com/realm/SwiftLint/releases/download/0.65.1/SwiftLintBinary.artifactbundle.zip",
      checksum: "c3a1d77647ca18c1b7e9be7dbc6cd4490d26422f28814b76370244ff61970869",
    ),
    .binaryTarget(
      name: "swiftformat",
      url: "https://github.com/nicklockwood/SwiftFormat/releases/download/0.64.7/swiftformat.artifactbundle.zip",
      checksum: "44b9cacf63d3a7d1610ad03b3b0556514df70bdcc6ba24cd9b3abad345c957f1",
    ),
  ],
)
