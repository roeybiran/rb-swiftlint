import Foundation
import PackagePlugin

// MARK: - RBLint

@main
struct RBLint: BuildToolPlugin {

  // MARK: Internal

  func createBuildCommands(context: PluginContext, target: Target) async throws -> [Command] {
    guard let target = target as? SourceModuleTarget else { return [] }
    return try commands(
      swiftLint: context.tool(named: "swiftlint").url,
      swiftFormat: context.tool(named: "swiftformat").url,
      workDirectory: context.pluginWorkDirectoryURL,
      files: target.sourceFiles(withSuffix: "swift").map(\.url),
    )
  }

  // MARK: Private

  private func commands(swiftLint: URL, swiftFormat: URL, workDirectory: URL, files: [URL]) -> [Command] {
    guard !files.isEmpty else { return [] }

    let configs = URL(fileURLWithPath: #filePath)
      .deletingLastPathComponent()
      .deletingLastPathComponent()
      .deletingLastPathComponent()
      .appendingPathComponent("Configs")

    return [
      .prebuildCommand(
        displayName: "SwiftLint",
        executable: swiftLint,
        arguments: [
          "lint",
          "--strict",
          "--quiet",
          "--config",
          configs.appendingPathComponent("airbnb/swiftlint.yml").path,
          "--config",
          configs.appendingPathComponent("own/swiftlint.yml").path,
          "--cache-path",
          workDirectory.appendingPathComponent("Cache").path,
        ] + files.map(\.path),
        outputFilesDirectory: workDirectory.appendingPathComponent("Output"),
      ),
      .prebuildCommand(
        displayName: "SwiftFormat",
        executable: swiftFormat,
        arguments: files.map(\.path) + [
          "--lint",
          "--config",
          configs.appendingPathComponent("airbnb/airbnb.swiftformat").path,
          "--config",
          configs.appendingPathComponent("own/own.swiftformat").path,
          "--cache",
          workDirectory.appendingPathComponent("swiftformat.cache").path,
        ],
        outputFilesDirectory: workDirectory.appendingPathComponent("Output"),
      ),
    ]
  }

}

#if canImport(XcodeProjectPlugin)
import XcodeProjectPlugin

extension RBLint: XcodeBuildToolPlugin {
  func createBuildCommands(context: XcodePluginContext, target: XcodeTarget) throws -> [Command] {
    try commands(
      swiftLint: context.tool(named: "swiftlint").url,
      swiftFormat: context.tool(named: "swiftformat").url,
      workDirectory: context.pluginWorkDirectoryURL,
      files: target.inputFiles.map(\.url).filter { $0.pathExtension == "swift" },
    )
  }
}
#endif
