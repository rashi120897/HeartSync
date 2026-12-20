# AGENTS.md

Rules for any AI agent working in this repository. Read this file fully before making changes.

This file is the source of truth. Cursor also loads project rules and skills:

- `.cursor/rules/architecture.mdc` — module boundaries, always applied
- `.cursor/rules/mvvm-swiftui.mdc` — View and ViewModel conventions for matching Swift files
- `.cursor/rules/asset-organization.mdc` — feature images in the global app asset catalog, grouped by feature
- `.agents/skills/ios-code-review/SKILL.md` — review a change, then run lint, build, and test
- `.agents/skills/add-feature/SKILL.md` — add a feature by copying FeatureHome

## Project

- App name: SampleAppiOS
- Bundle ID: com.company.sampleappios
- Minimum iOS: 17.0 (required for @Observable)
- Xcode: latest stable. Swift 6 language mode with strict concurrency checking ON.
- UI: SwiftUI only. Use UIKit only via UIViewRepresentable when SwiftUI has no equivalent, and say why in a comment.
- Architecture: MVVM with protocol-based dependency injection.

## Build, test, lint

Always verify your work with these commands before saying a task is done. If XcodeBuildMCP is available, you may use its tools instead.

```bash
# Build
xcodebuild -project SampleAppiOS.xcodeproj -scheme SampleAppiOS \
  -destination 'platform=iOS Simulator,name=iPhone 17' build | xcbeautify

# Test (app + all package tests)
xcodebuild -project SampleAppiOS.xcodeproj -scheme SampleAppiOS \
  -destination 'platform=iOS Simulator,name=iPhone 17' test | xcbeautify

# Lint and format
swiftlint lint --strict
swift format lint --recursive App Packages
swift format --in-place --recursive App Packages
```

Run `xcrun simctl list devices available` if the simulator name above does not exist.

## Project structure

```
App/                      Thin app target: entry point, composition root, resources, config
  SampleAppiOSApp.swift
  AppContainer.swift      Creates concrete services and wires dependencies
  Resources/              Assets.xcassets, Localizable.xcstrings
  Config/                 Debug.xcconfig, Release.xcconfig
Packages/SampleAppiOSModules/
  Sources/
    Core/                 Domain models, protocols, shared utilities. No UI.
    Networking/           APIClient, endpoints, DTOs, mapping to domain models
    Persistence/          Local storage (SwiftData / file / Keychain wrappers)
    DesignSystem/         Colors, typography, spacing, reusable components
    Feature<Name>/        One target per feature: Views, ViewModels, feature routes
  Tests/                  One test target per source target
```

Module dependency rules:

- Core depends on nothing.
- Networking and Persistence depend only on Core.
- DesignSystem depends on nothing (or Core for shared types).
- Feature* targets depend on Core and DesignSystem and on service protocols, never on concrete implementations.
- Feature targets never depend on each other. Cross-feature navigation goes through the app shell.
- Only the App target knows about concrete implementations.
- New code goes in the package, not the app target, unless it is app wiring.

## MVVM rules

- View: layout and binding only. No business logic, no networking, no formatting logic beyond trivial cases.
- ViewModel: `@MainActor @Observable final class`. Holds view state, handles user intents, calls services. Imports Observation and Foundation, not SwiftUI.
- Model: plain structs in Core, Sendable, Equatable, Hashable where useful.
- Service: protocol in Core (or the feature), concrete implementation in Networking / Persistence.
- ViewModels receive all dependencies through init as protocols. No singletons, no `.shared` access inside ViewModels.
- Expose loading state as an enum, not loose booleans:

```swift
enum ViewState<Value: Sendable>: Sendable {
    case idle
    case loading
    case loaded(Value)
    case failed(String)
}
```

- User actions are methods with intent names: `func refresh() async`, `func didTapSave()`, not `func handle(_:)` dispatchers.
- The view that creates a ViewModel owns it with `@State`. Child views receive it as a plain `let` property, or `@Bindable` when they need bindings.
- Do not use `ObservableObject`, `@Published`, `@StateObject`, or `@ObservedObject` in new code.

## SwiftUI rules

- Keep views small. Extract subviews when a body exceeds about 40 lines or nests more than 3 levels.
- Every view has a `#Preview` using mock dependencies. Previews must not hit the network.
- Use `NavigationStack` with typed, Hashable route enums. No `NavigationView`.
- Use `.task {}` for async work tied to view lifetime, not `onAppear` + `Task {}`.
- Use DesignSystem tokens for colors, fonts, and spacing. No hard-coded colors or magic numbers in feature views.
- Use `LocalizedStringKey` / String Catalog for all user-facing text.
- Support Dynamic Type and Dark Mode. Add `accessibilityLabel` to icon-only buttons and images that carry meaning.

## Concurrency

- Swift 6 strict concurrency must compile with zero warnings.
- Use async/await. No completion handlers, no Combine for new code, no DispatchQueue unless wrapping a legacy API.
- ViewModels are `@MainActor`. Services are actors or Sendable final classes.
- Never use `@unchecked Sendable` or `nonisolated(unsafe)` without a comment explaining why it is safe.
- Do not create detached tasks unless there is a clear reason.

## Networking

- One `APIClient` protocol in Core, implemented with URLSession async APIs in Networking.
- Endpoints are typed values (path, method, query, body), not string concatenation at call sites.
- DTOs (Decodable) stay inside Networking and are mapped to domain models before leaving the module.
- Base URL comes from build configuration (xcconfig → Info.plist), never hard-coded.
- No secrets in source control.

## Errors and logging

- Define domain error enums conforming to `Error` (and `LocalizedError` where shown to users).
- ViewModels map errors to user-facing messages. Views never inspect raw errors.
- No silent `try?` unless failure genuinely does not matter, with a comment saying so.
- Use `os.Logger` with subsystem = bundle ID and one category per module. No `print` in committed code.
- Never log personal or sensitive data.

## Testing

- Use Swift Testing (`import Testing`, `@Test`, `#expect`). XCTest only for UI tests.
- Every ViewModel has unit tests covering: initial state, success, failure, and each user intent.
- Test with hand-written mocks/fakes that conform to the service protocols. No mocking frameworks.
- Unit tests never touch the real network or disk. Stub networking with a custom `URLProtocol`.
- Keep a single UI smoke test that launches the app and checks the first screen.

## Code style

- SwiftLint and swift-format must pass. Do not disable rules inline without a comment.
- No force unwraps (`!`) or `try!` outside tests and previews.
- `final` by default for classes. `private` by default for members; widen only when needed.
- `public` only for API that another module actually uses.
- Prefer value types. Prefer `let` over `var`.
- Doc comments (`///`) on public types and non-obvious methods only.

## Do not

- Do not edit `*.xcodeproj/project.pbxproj` by hand. The app uses folder-synchronized groups; add files on disk. If a project-level change is required, stop and ask.
- Do not add third-party dependencies without asking first.
- Do not change signing, bundle IDs, or entitlements.
- Do not delete or weaken tests to make them pass.
- Do not introduce new architecture patterns (TCA, VIPER, coordinators, etc.) without asking.

## Workflow

- For any task larger than a small fix, write a short plan first and wait for approval.
- Make small, focused changes. One concern per change.
- Build, test, and lint before reporting done.
- Report: what changed, files touched, how it was verified, and anything uncertain.

## Definition of done

- Builds with zero errors and zero concurrency warnings.
- All tests pass, and new logic has tests.
- SwiftLint and swift-format pass.
- New views have previews.
- No rule in this file is broken.
