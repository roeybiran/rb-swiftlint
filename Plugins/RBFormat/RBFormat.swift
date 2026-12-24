import Foundation
import PackagePlugin

// MARK: - RBFormat

@main
struct RBFormat: CommandPlugin {

  // MARK: Internal

  func performCommand(context: PluginContext, arguments: [String]) async throws {
    guard arguments.allSatisfy({ $0 == "--check" }) else { throw RBFormatError.usage }

    let root = try git(["rev-parse", "--show-toplevel"], in: context.package.directoryURL)
      .trimmingCharacters(in: .newlines)
    let rootURL = URL(fileURLWithPath: root)
    let files = try git(["ls-files", "-z", "--cached", "--others", "--exclude-standard", "--", "*.swift"], in: rootURL)
      .split(separator: "\0")
      .map { rootURL.appendingPathComponent(String($0)).path }
      .filter { FileManager.default.fileExists(atPath: $0) }

    guard !files.isEmpty else { return }

    let configs = URL(fileURLWithPath: #filePath)
      .deletingLastPathComponent()
      .deletingLastPathComponent()
      .deletingLastPathComponent()
      .appendingPathComponent("Configs")

    let swiftFormat = try context.tool(named: "swiftformat").url
    for _ in 0..<(arguments.isEmpty ? 2 : 1) {
      let process = Process()
      process.executableURL = swiftFormat
      process.currentDirectoryURL = rootURL
      process.arguments = files + [
        "--config",
        configs.appendingPathComponent("airbnb/airbnb.swiftformat").path,
        "--config",
        configs.appendingPathComponent("own/own.swiftformat").path,
        "--cache",
        "ignore",
      ] + (arguments.isEmpty ? [] : ["--lint"])
      try process.run()
      process.waitUntilExit()

      if process.terminationStatus != 0 {
        Diagnostics.error(arguments.isEmpty ? "Formatting failed" : "Some files need formatting")
        return
      }
    }
  }

  // MARK: Private

  private func git(_ arguments: [String], in directory: URL) throws -> String {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/git")
    process.arguments = arguments
    process.currentDirectoryURL = directory
    process.environment = ProcessInfo.processInfo.environment.filter { !$0.key.hasPrefix("GIT_") }

    let pipe = Pipe()
    process.standardOutput = pipe
    try process.run()
    let output = pipe.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()

    guard process.terminationStatus == 0 else { throw RBFormatError.git(arguments.joined(separator: " ")) }
    return String(decoding: output, as: UTF8.self)
  }

}

// MARK: - RBFormatError

enum RBFormatError: Error, CustomStringConvertible {
  case usage
  case git(String)

  var description: String {
    switch self {
    case .usage: "usage: swift package rb-format [--check]"
    case .git(let command): "git \(command) failed"
    }
  }
}
