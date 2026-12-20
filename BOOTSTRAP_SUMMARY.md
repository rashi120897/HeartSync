# SampleAppiOS bootstrap summary

This document is for sharing status. It covers the ten bootstrap phases, what is ready to use, and what is still open.

**App:** SampleAppiOS  
**Bundle ID:** `com.company.sampleappios`  
**Minimum iOS:** 17.0  
**Stack:** SwiftUI, MVVM, Swift 6 strict concurrency, local SPM package  
**Date:** 18 December 2026

## Current status

Phases 0 through 10 are implemented in this working tree. After those phases, the repo also gained Cursor rules and project skills for AI-assisted development.

Local verification after Phase 10:

- `make lint` succeeded
- `make build` succeeded on iPhone 17
- `make test` succeeded, including the UI smoke test and package tests

The app runs on the simulator. Launch with `-useMockData` to show the Home list without a live API.

## What you can do today

- Open `SampleAppiOS.xcodeproj` and run the `SampleAppiOS` scheme on iPhone 17
- Build, test, lint, and format with `make build`, `make test`, `make lint`, and `make format`
- Browse Home items, open item detail, pull to refresh, and view Settings
- See app version and environment name on Settings
- Run the UI smoke test: launch with mock data, confirm the Home list, tap a row, confirm detail
- Add a new feature by following `docs/ADDING_A_FEATURE.md`
- Ask Cursor to review a change with `/ios-code-review` or add a feature with `/add-feature`

Demo launch:

```bash
xcrun simctl launch booted com.company.sampleappios -useMockData
```

Without `-useMockData`, Home calls `https://api.debug.example.com/items`. That host is a placeholder, so Home shows the error state until a real API is configured.

## Phase-by-phase

### Phase 0: Project scaffold

**Status:** Done

An empty SwiftUI app was created and committed as the starting point. The later project file is generated from `project.yml` with XcodeGen. `AGENTS.md` and `BOOTSTRAP_PLAN.md` are in the repo root.

Initial commit: `Scaffold the empty SampleAppiOS Xcode project for Phase 0.`

### Phase 1: Tooling and quality gates

**Status:** Done

- `.swiftlint.yml` with `force_unwrapping`, `force_try`, `explicit_init`, and `sorted_imports`
- `.swift-format` with 4-space indent and 120-character lines
- SwiftLint run-script build phase
- Makefile targets: `build`, `test`, `lint`, `format`
- README with setup and make commands

### Phase 2: Package structure

**Status:** Done

Local package `Packages/SampleAppiOSModules` with iOS 17 and Swift tools 6.2.

Library targets:

- `Core`
- `Networking`
- `Persistence`
- `DesignSystem`
- `FeatureHome`
- `FeatureSettings`

Each library has a matching test target. The app target links all six products.

### Phase 3: Core foundation

**Status:** Done

`Core` now contains:

- `ViewState`
- `AppError`
- `Logger.make(category:)`
- `AppEnvironment`
- `Item`
- `ItemRepository`
- `APIClient`, `Endpoint`, and related networking protocols
- `KeyValueStore` and `KeychainStore` protocols

Tests cover environment parsing and error messages.

### Phase 4: Configuration and environments

**Status:** Done

- `App/Config/Debug.xcconfig` and `Release.xcconfig`
- `API_BASE_URL` and `ENVIRONMENT_NAME` flow through Info.plist
- `Secrets.example.xcconfig` is committed; real `Secrets.xcconfig` is git-ignored
- Debug launch logs the environment name

Debug API: `https://api.debug.example.com`  
Release API: `https://api.example.com`

### Phase 5: Networking and persistence

**Status:** Done

Networking:

- Typed `Endpoint`
- `URLSessionAPIClient` with JSON decoding, status checks, and `AppError` mapping
- `RemoteItemRepository` with DTO-to-domain mapping
- `MockURLProtocol` for tests

Persistence:

- UserDefaults `KeyValueStore`
- Keychain token store
- SwiftData left out, as planned

Tests cover successful decoding, HTTP errors, decoding failures, repository mapping, and a key-value round trip. They do not use the real network.

### Phase 6: Design system

**Status:** Done

- Semantic colors with light and dark variants
- Dynamic Type typography tokens
- Spacing, radius, and 44pt minimum hit target
- `PrimaryButton`, `LoadingView`, `ErrorView`, `EmptyStateView`
- Previews for light, dark, and large Dynamic Type

### Phase 7: Reference feature

**Status:** Done

`FeatureHome` is the MVVM template:

- `HomeViewModel` with `load()`, `refresh()`, and `didSelect(_:)`
- `HomeView` owns the ViewModel and switches on `ViewState`
- `ItemRow`, `HomeRoute`, `ItemDetailView`
- `MockItemRepository` for previews and tests
- Previews for loaded, loading, empty, and error
- ViewModel tests for idle, success, failure, empty, refresh, and selection

`FeatureSettings` shows app version and environment name with the same pattern.

### Phase 8: App shell and composition root

**Status:** Done

- `AppContainer` creates environment, API client, and repositories
- `RootView` hosts Home and Settings tabs
- `SampleAppiOSApp` creates the container once
- `-useMockData` switches Home to mock items

Home and Settings each own a `NavigationStack`. The tab shell does not wrap a second stack.

### Phase 9: Testing polish and UI smoke test

**Status:** Done

- Accessibility identifiers: `home.list`, `home.item.<id>`, `home.detail`
- One UI test launches with `-useMockData`, checks the Home list, taps a row, and checks detail
- `make test` runs app unit tests, the UI test, and all package tests

### Phase 10: CI and documentation

**Status:** Implemented locally. GitHub CI has not run yet.

- `.github/workflows/ci.yml` selects Xcode 26.5 and runs lint, build, and test on iPhone 17 / iOS 26.5
- `docs/ARCHITECTURE.md` covers modules, dependency rules, MVVM, and data flow
- `docs/ADDING_A_FEATURE.md` is the checklist for copying FeatureHome

### After Phase 10: Cursor rules and skills

**Status:** Done

- `AGENTS.md` remains the always-on source of truth
- `.cursor/rules/architecture.mdc` is always applied
- `.cursor/rules/mvvm-swiftui.mdc` applies to matching View and ViewModel files
- `.agents/skills/ios-code-review/SKILL.md` reviews a change and runs lint, build, and test
- `.agents/skills/add-feature/SKILL.md` copies the FeatureHome pattern

## Architecture at a glance

```text
App target
  SampleAppiOSApp → AppContainer → RootView
    Home tab → FeatureHome
    Settings tab → FeatureSettings

Packages/SampleAppiOSModules
  Core            domain models, protocols, shared types
  Networking      URLSession client, DTOs, remote repositories
  Persistence     UserDefaults and Keychain
  DesignSystem    tokens and shared UI
  FeatureHome     reference MVVM feature
  FeatureSettings version and environment screen
```

Data flow for Home:

`HomeView` → `HomeViewModel` → `ItemRepository` → `RemoteItemRepository` → `APIClient` → URLSession

Only the app target knows concrete implementations. Feature modules depend on `Core` and `DesignSystem`.

## How to verify

```bash
make lint
make build
make test
```

Useful files:

- [README.md](README.md) — setup and make targets
- [AGENTS.md](AGENTS.md) — coding rules
- [BOOTSTRAP_PLAN.md](BOOTSTRAP_PLAN.md) — original phase plan
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — architecture
- [docs/ADDING_A_FEATURE.md](docs/ADDING_A_FEATURE.md) — how to add a feature
- `.cursor/rules/` — Cursor project rules
- `.agents/skills/` — on-demand review and add-feature skills

## Still open

These items are outside the completed local bootstrap, or still need a human step:

- Phases 1–10 are uncommitted. Git currently has only the Phase 0 scaffold commit.
- The repo has no git remote, so the GitHub Actions workflow has not run on a pull request.
- Debug and Release API URLs are placeholders.
- No development team is set for device signing.
- Out of scope for this bootstrap: SwiftData, authentication, analytics, push notifications, feature flags, Fastlane/TestFlight, and snapshot tests.

## Ready for handoff?

Yes, for local development. A developer can clone or copy this tree, run `make build` / `make test` / `make lint`, launch with `-useMockData`, and add a feature from the docs.

For CI handoff, commit the bootstrap work, add a remote, and open a pull request so the workflow can run.
