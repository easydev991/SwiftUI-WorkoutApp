# AGENTS.md

## Project Overview

SwiftUI WorkoutApp — iOS street workout app, Swift 6.3, iOS 16+, MVVM architecture, modular structure. Xcode project (`.xcodeproj`) with local Swift Packages under `SwiftUI-WorkoutApp/Libraries/` and external SPM dependencies (e.g. Firebase).

## Build / Format / Test Commands

Builds and tests — via **xcode MCP** (`BuildProject`, `RunSomeTests`/`RunAllTests`) with explicit `workspaceIdentifier` from `XcodeListWorkspaces`. An MCP call error is NOT a reason for fallback — fix the command and retry. Do not run builds or app tests with shell `xcodebuild` (`make testflight`/fastlane and `make check-ios` are the only exceptions: check-ios does a clean Release build with shell `xcodebuild` solely as the source of the compiler-warning log for `check-var-let-for-petprojects` and `check-compiler-warnings-for-petprojects`; tests and all other builds stay on xcode MCP).

- Run/report details and local package tests: `.agents/rules/test-execution.md` + `.agents/rules/running-tests.md` — load them, do not restate here.

### Format

```sh
make format
```

A pre-push git hook (`.githooks/pre-push`) enforces `swiftformat --lint .`, swiftlint (`--strict`), markdownlint over `**/*.md` and the my-tools standards gate (`check-swift-standards-for-petprojects --repo .`) — violations reject the push (the standards gate degrades to a warning without my-tools).

A pre-commit git hook (`.githooks/pre-commit`) lints staged files: swiftlint (`--strict`) and `swiftformat --lint` for `*.swift`, markdownlint for `*.md`, plus the my-tools standards gate (`check-swift-standards-for-petprojects --files`; warning and skip without my-tools) — violations fail the commit. Fix them (`swiftlint --fix <files>` or manually) and commit again; do not bypass the hook. Formatting rules are disabled in `.swiftlint.yml` on purpose (swiftformat owns formatting).

## Agent Workflow Checklist

1. Study `docs/feature-map.md` for the affected area before changing functionality; update it when behavior changes.
2. Keep the changeset minimal — no speculative refactors.
3. Run `make format` after every code change.
4. Tests via xcode MCP — details in `.agents/rules/test-execution.md` and the `testing` skill.

## Project Structure

```
SwiftUI-WorkoutApp/
├── Screens/               # All screens (Root, Parks, Events, Profile, Messages, More, Common)
├── Services/              # Business logic (DefaultsService, ParksManager, GeocodingService, etc.)
├── Libraries/             # Local Swift Packages
│   ├── SWModels/          # Shared data models (Codable structs)
│   ├── SWNetwork/         # Network layer
│   ├── SWNetworkClient/   # API client (SWClient implementing protocol-based clients)
│   ├── SWUtils/           # Shared utilities
│   ├── SWKeychain/        # Keychain wrapper
│   ├── SWDesignSystem/    # Design system (colors, fonts, components)
│   ├── CachedAsyncImage/  # Async image caching
│   └── ClusteringMapView/ # Map clustering
├── Extensions/            # Swift extensions
├── EnvironmentKeys/       # Custom SwiftUI environment keys
├── PreviewContent/        # SwiftUI preview data
├── Resources/             # Assets and resources
├── WorkoutAppTests/       # Unit tests (repo root)
└── WorkoutAppUITests/     # UI tests (repo root)
```

ViewModels live as extensions in the same file or a `+ViewModel.swift` file next to their screen.

## Architecture & Patterns

- **MVVM**: Views → ViewModel (ObservableObject) → Service/Manager → Client
- **DI**: `@EnvironmentObject` for passing services/view models down the hierarchy
- **Single user**: Only one user at a time; logout clears all user data
- **Network layer**: Protocol-based client interfaces in `SWNetworkClient` package (`Sources/SWNetworkClient/Protocols/`). `SWClient` conforms to all client protocols
- **State management**: `@State` for local, `@Published` + `ObservableObject` for view models, `@AppStorage` for UserDefaults, `@KeychainWrapper` for Keychain, `SWFileManager` for JSON file storage

## Code Style Guidelines

### Imports

- Sort imports alphabetically (swiftformat `sortImports`)
- `@testable import` last in test files
- Framework imports first (`import Foundation`, `import SwiftUI`), then project modules (`import SWModels`)

### Formatting (.swiftformat)

- Max line width: 140 characters, trailing/semicolons: never
- `self`: only in `init` and closures
- `#if`/`#endif`: no indent; braces: same-line
- `@ViewBuilder` only for conditional logic (`if/else`) or multiple views — NOT for simple containers

### Naming & Type Conventions

- **ViewModels**: `SomeScreen.ViewModel` (nested type) or `SomeScreen+ViewModel.swift` (extension); `@MainActor final class ... : ObservableObject`
- **Services/Managers**: `SomethingService` / `SomethingManager`; with mutable state: `final class`, without: `struct`
- **Models**: `struct` with `Codable`, suffix `Response` for API response models
- **One file = one component/type**
- **View fragments**: `var` fragments always take the `View` suffix (`var finishButtonView: some View`, rule `view_var_fragment_without_suffix`); a parameterless fragment is a `var`, a fragment with parameters is a `func make…View` — enforced by the `custom_rules` section of `.swiftlint.yml` (synced from my-tools) and the pre-commit standards gate
- **View properties without params**: `var someView: some View`
- **View factory methods with params**: `func makeSomeView(for:) -> some View`

### Error Handling & Logging

- Force unwrap (`!`) запрещён — см. `.agents/rules/safe-optional-unwrapping.md`
- Use `OSLog` (`Logger`), NOT `print()` or TODO comments
- Logger: `Logger(subsystem: Bundle.main.bundleIdentifier!, category: "ClassName")`

### Testing

All test conventions, frameworks, run workflow and gotchas live in the `testing` skill (`.agents/skills/testing/SKILL.md`) and in `.agents/rules/test-execution.md` + `safe-optional-unwrapping.md` — load them, do not restate them here.

## Quirks

- Do not pin tool versions or device names anywhere (they change with Xcode releases): versions live in `README.md` badges (auto-updated by `make update_readme_versions`); simulator destination is chosen by xcode MCP.

## Prohibited Actions

- Do NOT use UIKit when SwiftUI suffices (UIKit acceptable when SwiftUI cannot provide needed functionality)
- Do NOT use Core Data
- Do NOT leave unused code after refactoring
- Do NOT add unused methods/functions "just in case"
- Do NOT modify files outside this project without explicit approval
