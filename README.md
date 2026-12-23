# rb-swiftlint

Shared Swift linting and formatting for packages and Xcode projects, built on the [Airbnb Swift Style Guide](https://github.com/airbnb/swift).

| Plugin | Runs | Does |
|---|---|---|
| `RBLint` | On every build | Runs SwiftLint and checks formatting with SwiftFormat. Violations fail the build. Files are never changed. |
| `RBFormat` | On demand | Fixes formatting with SwiftFormat. |

SwiftLint and SwiftFormat are pinned in `Package.swift`, so nothing needs to be installed separately.

## Swift packages

```swift
dependencies: [
  .package(url: "https://github.com/roeybiran/rb-swiftlint", from: "1.0.0")
],
targets: [
  .target(
    name: "MyTarget",
    plugins: [.plugin(name: "RBLint", package: "rb-swiftlint")]
  )
]
```

## Xcode projects

Add this package to the project, then add `RBLint` to each target under Build Phases > Run Build Tool Plug-ins. Xcode asks to trust the plugin on the first build. For `xcodebuild`, pass `-skipPackagePluginValidation`.

## Formatting

Run from the repository root, pointing `--package-path` at any package that depends on `rb-swiftlint`. It covers every Swift file in the repository that git does not ignore.

```sh
swift package --package-path Packages/Core --allow-writing-to-directory "$PWD" rb-format
```

Report without changing files:

```sh
swift package --package-path Packages/Core rb-format --check
```

## Rules

- `Configs/airbnb` is copied from airbnb/swift 1.2.0. The only change replaces the deprecated `redundantViewBuilder` rule with `contentBuilder` in `implicit` mode.
- `Configs/own` is layered on top.

In `Configs/own`, use `opt_in_rules`, `disabled_rules` and `custom_rules` for SwiftLint, and `--enable` and `--disable` for SwiftFormat. `only_rules` and `--rules` replace Airbnb's rules instead of adding to them.
