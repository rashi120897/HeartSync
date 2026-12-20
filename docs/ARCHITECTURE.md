# Architecture

SampleAppiOS is a SwiftUI + MVVM app. Feature UI lives in a local Swift package. The app target is a thin shell that wires concrete services and hosts the tab bar.

## Module diagram

```mermaid
flowchart TB
  App[App target]
  FeatureHome[FeatureHome]
  FeatureSettings[FeatureSettings]
  DesignSystem[DesignSystem]
  Networking[Networking]
  Persistence[Persistence]
  Core[Core]

  App --> FeatureHome
  App --> FeatureSettings
  App --> Networking
  App --> Persistence
  App --> DesignSystem
  App --> Core

  FeatureHome --> Core
  FeatureHome --> DesignSystem
  FeatureSettings --> Core
  FeatureSettings --> DesignSystem
  Networking --> Core
  Persistence --> Core
```

Package products live in `Packages/SampleAppiOSModules`. Only the app target links concrete implementations such as `URLSessionAPIClient` and `RemoteItemRepository`.

## Dependency rules

- `Core` depends on nothing. It holds domain models, service protocols, `ViewState`, `AppError`, logging, and environment parsing.
- `Networking` and `Persistence` depend only on `Core`.
- `DesignSystem` depends on nothing except its own asset catalog.
- `Feature*` targets depend on `Core` and `DesignSystem`. They talk to services through protocols, never through Networking or Persistence types.
- Feature targets never depend on each other. Cross-feature navigation goes through `RootView` in the app shell.
- New feature code goes in the package. The app target stays limited to entry point, composition root, resources, and config.

## MVVM responsibilities

| Layer | Owns | Does not own |
| --- | --- | --- |
| View | Layout, binding, DesignSystem components, navigation chrome | Business logic, networking, error mapping |
| ViewModel | `@MainActor @Observable` state, user intents, service calls, user-facing error strings | SwiftUI types, concrete API clients |
| Model | Plain `Sendable` structs in `Core` | UI or transport details |
| Service protocol | The capability a feature needs, such as `ItemRepository` | How data is fetched or stored |
| Concrete service | URLSession, UserDefaults, Keychain, DTO mapping | Screens or view state |

Views that create a ViewModel own it with `@State`. Child views receive the ViewModel as `let`, or `@Bindable` when they need bindings. Loading is expressed as `ViewState`, not loose booleans.

## Data flow

Home is the reference path:

```mermaid
sequenceDiagram
  participant View as HomeView
  participant VM as HomeViewModel
  participant Repo as ItemRepository
  participant Remote as RemoteItemRepository
  participant Client as APIClient
  participant API as URLSession

  View->>VM: load() / refresh()
  VM->>Repo: fetchItems()
  Repo->>Remote: fetchItems()
  Remote->>Client: send(Endpoint)
  Client->>API: data(for:)
  API-->>Client: JSON + status
  Client-->>Remote: decoded DTOs
  Remote-->>VM: [Item]
  VM-->>View: ViewState.loaded or ViewState.failed
```

Step by step:

1. `SampleAppiOSApp` creates one `AppContainer`.
2. `AppContainer` loads `AppEnvironment` from Info.plist, which comes from `Debug.xcconfig` / `Release.xcconfig`.
3. Unless the process was launched with `-useMockData`, the container builds `URLSessionAPIClient` and `RemoteItemRepository`.
4. `RootView` shows `HomeView` with that repository.
5. `HomeView` owns `HomeViewModel` and calls `load()` from `.task`.
6. The ViewModel asks `ItemRepository` for items. The remote implementation calls `APIClient` with a typed `Endpoint`.
7. Networking decodes DTOs, maps them to `Item`, and returns domain models.
8. The ViewModel maps success to `.loaded` and failures to a user-facing `.failed` message.
9. Tapping a row calls `didSelect(_:)`, which pushes `HomeRoute.detail` onto the feature `NavigationStack`.

Settings follows the same MVVM split. The app shell injects version and environment name; `SettingsViewModel` exposes them as `ViewState<SettingsInfo>`.

## App shell

- `App/SampleAppiOSApp.swift` is the entry point.
- `App/AppContainer.swift` is the composition root. It is the only place that knows concrete repositories.
- `App/RootView.swift` hosts the Home and Settings tabs. Each feature already owns its `NavigationStack`.
- `-useMockData` swaps in `MockItemRepository` for previews, demos, and the UI smoke test.

## Testing

- ViewModel tests use hand-written mocks that conform to service protocols.
- Networking tests stub `URLSession` with `MockURLProtocol`.
- The UI smoke test launches with `-useMockData`, asserts the Home list, taps a row, and asserts the detail screen.
- `make test` runs the app unit/UI tests and the package tests.
