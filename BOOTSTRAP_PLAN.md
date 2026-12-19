# Bootstrap Plan: SampleAppiOS

Execution plan for bootstrapping a SwiftUI + MVVM iOS project with an AI agent. Follow AGENTS.md at all times.

How to execute this plan (agent):

- Work one phase at a time, in order.
- At the end of each phase: build, test, lint, then stop and report what you did, the files you touched, and the verification output. Wait for approval before starting the next phase.
- If something in this plan conflicts with AGENTS.md, AGENTS.md wins. If something is ambiguous, ask instead of guessing.

## Phase 0: Human setup (done by the developer, not the agent)

Creating the Xcode project from the command line is fragile, so do this by hand in Xcode (about 5 minutes):

1. Xcode → New Project → iOS App. Interface: SwiftUI. Language: Swift. Testing: Swift Testing. Storage: None.
2. Set bundle ID, team, and minimum deployment target (17.0).
3. Build Settings: Swift Language Version = Swift 6, Strict Concurrency Checking = Complete.
4. Rename the app source folder to `App/` and confirm it is a synchronized folder (blue folder icon).
5. Install tools: `brew install swiftlint xcbeautify`. (`swift-format` ships with the Xcode toolchain.)
6. Optional: install the SweetPad extension in Cursor and run "Generate Build Server Config". Add XcodeBuildMCP as an MCP server.
7. `git init`, add a standard Swift/Xcode `.gitignore`, commit.
8. Copy AGENTS.md and this file into the repo root. Fill in every placeholder.

Exit check: the empty app builds and runs on the simulator.

## Phase 1: Tooling and quality gates

Tasks:

- Add `.swiftlint.yml` with sensible defaults: enable `force_unwrapping`, `force_try`, `explicit_init`, `sorted_imports`; exclude `.build`, DerivedData, generated files.
- Add `.swift-format` configuration (4-space indent, line length 120).
- Add a SwiftLint run-script build phase only if it can be done without hand-editing `project.pbxproj`; otherwise document the manual step and ask the developer to add it.
- Add a Makefile (or `scripts/`) with targets: `build`, `test`, `lint`, `format`, using the commands in AGENTS.md.
- Add README.md with setup steps and the make targets.

Acceptance: `make build`, `make test`, `make lint` all succeed.

## Phase 2: Package structure

Tasks:

- Create local package `Packages/SampleAppiOSModules` with `Package.swift`:
  - Platforms: iOS 17. Swift tools version matching current Xcode. Swift 6 language mode.
  - Library targets: Core, Networking, Persistence, DesignSystem, FeatureHome, FeatureSettings.
  - Test targets: one per library target.
  - Dependencies between targets exactly as described in AGENTS.md.
- Add a placeholder source file in each target so it compiles.
- Stop and ask the developer to add the local package to the Xcode project and link the libraries to the app target (this touches the project file).

Acceptance: after the developer links the package, the app builds and `import Core` works in the app target. All empty test targets run.

## Phase 3: Core foundation

Tasks in Core:

- `ViewState<Value>` enum (see AGENTS.md).
- `AppError` domain error enum with LocalizedError messages.
- Logger extension: `Logger.make(category:)` using the bundle ID as subsystem.
- `AppEnvironment` struct read from Info.plist: `apiBaseURL`, `environmentName`.
- Service protocols needed by the sample feature (Phase 7), e.g. `ItemRepository` with `func fetchItems() async throws -> [Item]`.
- Domain model `Item` (Sendable, Identifiable, Hashable).
- Tests: AppEnvironment parsing, AppError messages.

Acceptance: builds with zero concurrency warnings; tests pass.

## Phase 4: Configuration and environments

Tasks:

- Add `App/Config/Debug.xcconfig` and `Release.xcconfig` with `API_BASE_URL` and `ENVIRONMENT_NAME`.
- Expose them through Info.plist keys read by AppEnvironment.
- Add Secrets.xcconfig pattern: `Secrets.example.xcconfig` committed, real `Secrets.xcconfig` git-ignored.
- Stop and ask the developer to assign the xcconfig files to build configurations in Xcode.

Acceptance: app logs the environment name on launch in Debug.

## Phase 5: Networking and persistence

Tasks in Networking:

- `Endpoint` type (path, method, query items, headers, body).
- `APIClient` protocol (in Core) and `URLSessionAPIClient` implementation: async, JSON decoding with a shared configured JSONDecoder, status code validation, mapping failures to AppError.
- `RemoteItemRepository` implementing `ItemRepository`, with DTO → domain mapping.
- `MockURLProtocol` in the test target for stubbing responses.

Tasks in Persistence:

- `KeyValueStore` protocol with a UserDefaults implementation.
- `KeychainStore` protocol and implementation for tokens (no third-party library).
- Leave SwiftData out unless the developer confirms it is needed.

Tests: success decoding, HTTP error mapping, decoding failure, repository mapping, key-value round trip.

Acceptance: all tests pass without network access.

## Phase 6: Design system

Tasks in DesignSystem:

- Color tokens (semantic names: background, surface, textPrimary, textSecondary, accent, destructive) with light and dark variants via an asset catalog in the package.
- Typography tokens built on Dynamic Type text styles.
- Spacing and corner radius constants.
- Components: `PrimaryButton`, `LoadingView`, `ErrorView(message:retry:)`, `EmptyStateView`.
- A preview for each component in light, dark, and large Dynamic Type.

Acceptance: previews render; components are accessible (labels, hit targets ≥ 44pt).

## Phase 7: Reference feature (the MVVM template)

This feature is the pattern every future feature copies. Keep it clean and well commented.

Tasks in FeatureHome:

- `HomeViewModel`: `@MainActor @Observable final class`, init takes `ItemRepository`. State: `ViewState<[Item]>`. Intents: `load() async`, `refresh() async`, `didSelect(_ item: Item)`.
- `HomeView`: owns the ViewModel via `@State`, switches over state using DesignSystem components, `.task { await viewModel.load() }`, `.refreshable`.
- `ItemRow` subview.
- `HomeRoute` enum for in-feature navigation (e.g. `.detail(Item)`) and a simple `ItemDetailView`.
- `MockItemRepository` (in the feature, used by previews and tests) with configurable success, failure, and empty results.
- Previews: loaded, loading, empty, error.
- Tests (FeatureHomeTests): initial state is `.idle`; `load()` success → `.loaded`; failure → `.failed` with the mapped message; empty list; `refresh()` reloads.
- FeatureSettings: minimal screen with app version and environment name, following the same pattern.

Acceptance: ViewModel tests pass; previews render all states; no business logic in views.

## Phase 8: App shell and composition root

Tasks in App/:

- `AppContainer`: creates AppEnvironment, URLSessionAPIClient, repositories, and exposes factory methods such as `makeHomeViewModel()`.
- `RootView` with a `TabView` (Home, Settings), each tab wrapping its own `NavigationStack`.
- `SampleAppiOSApp` creates AppContainer once and passes it down.
- A launch-argument switch (e.g. `-useMockData`) that makes the container use mock repositories, for UI tests and demos.

Acceptance: app runs on the simulator; Home loads data (mock or real); navigation to detail works; Settings shows the environment.

## Phase 9: Testing polish and UI smoke test

Tasks:

- One UI test: launch with `-useMockData`, verify the Home list appears, tap a row, verify detail appears.
- Add accessibility identifiers needed by the UI test only.
- Confirm the full test suite runs with one `make test`.

Acceptance: full suite green.

## Phase 10: CI and documentation

Tasks:

- GitHub Actions workflow (or the team's CI) on pull requests: select Xcode, `swiftlint lint --strict`, `swift format lint`, `xcodebuild test`.
- `docs/ARCHITECTURE.md`: module diagram, dependency rules, MVVM responsibilities, how data flows View → ViewModel → Repository → APIClient.
- `docs/ADDING_A_FEATURE.md`: step-by-step checklist that copies the FeatureHome pattern (new target, ViewModel, View, routes, mocks, tests, wiring in AppContainer).

Acceptance: CI passes on a test PR; a new developer could add a feature from the docs alone.

## Out of scope for bootstrap (decide later)

- SwiftData / Core Data models
- Authentication flow
- Analytics and crash reporting
- Push notifications
- Feature flags
- Fastlane, TestFlight, and release automation
- Snapshot testing

## Kickoff prompt for the agent

Read AGENTS.md and BOOTSTRAP_PLAN.md fully. Phase 0 is done. Start Phase 1. Before writing code, give me a short plan for this phase. After implementing, run build, test, and lint, then report and stop.
