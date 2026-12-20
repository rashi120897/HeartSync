# Adding a feature

Copy the FeatureHome pattern. Keep the feature in the local package, depend only on `Core` and `DesignSystem`, and wire concrete services in `AppContainer`.

Replace `Profile` with the new feature name in the steps below.

## Checklist

1. Add the package targets.
2. Add domain types and a service protocol in `Core` if the feature needs them.
3. Add networking or persistence implementations if the feature loads remote or local data.
4. Add the ViewModel, View, routes, and mock.
5. Add previews and ViewModel tests.
6. Link the new product to the app target.
7. Wire the feature in `AppContainer` and `RootView`.
8. Run `make format`, `make lint`, `make build`, and `make test`.

## 1. Add package targets

Edit `Packages/SampleAppiOSModules/Package.swift`:

- Add a library product named `FeatureProfile`.
- Add a `.target` that depends on `Core` and `DesignSystem`.
- Add a `.testTarget` named `FeatureProfileTests` that depends on `FeatureProfile` and `Core`.

Create:

```text
Packages/SampleAppiOSModules/Sources/FeatureProfile/
Packages/SampleAppiOSModules/Tests/FeatureProfileTests/
```

Put at least one source file in each new folder so the package compiles.

## 2. Add domain types in Core

If the feature needs shared models or a repository:

- Add a `Sendable` model in `Sources/Core`.
- Add a service protocol in `Sources/Core`, for example `ProfileRepository`.
- Keep DTOs and URL paths out of `Core`.

Reuse `ViewState`, `AppError`, and `Logger.make(category:)` instead of inventing new loading or error types.

## 3. Implement services outside the feature

- Remote APIs: add a DTO, mapping, and repository in `Networking`. Call `APIClient` with a typed `Endpoint`.
- Local storage: add the implementation in `Persistence`.
- Tests: stub the network with `MockURLProtocol`. Do not hit the real network or disk.

The feature target must not import `Networking` or `Persistence`.

## 4. Copy the FeatureHome MVVM files

Create these files in `Sources/FeatureProfile`, using FeatureHome as the template:

| File | Role |
| --- | --- |
| `ProfileViewModel.swift` | `@MainActor @Observable final class`. Init takes protocol dependencies. Exposes `ViewState`. User actions are intent methods such as `load() async`. |
| `ProfileView.swift` | Owns the ViewModel with `@State`. Switches over `ViewState` with DesignSystem components. Uses `.task { await viewModel.load() }`. |
| `ProfileRoute.swift` | `Hashable` route enum for in-feature navigation. |
| Detail or child views | Small subviews. Keep each `body` short. |
| `MockProfileRepository.swift` | Configurable success, empty, and failure results for previews and tests. |

Rules to keep while copying:

- ViewModels import `Observation` and `Foundation`, not SwiftUI.
- Views use DesignSystem tokens for color, type, and spacing.
- User-facing text uses `LocalizedStringKey` or the String Catalog.
- Every view has a `#Preview` that uses the mock repository.
- Add accessibility identifiers only if a UI test needs them.

## 5. Add tests

In `Tests/FeatureProfileTests`, cover:

- Initial state is `.idle`
- Success moves to `.loaded`
- Failure maps to `.failed` with the user-facing message
- Empty results, if the screen can be empty
- Each user intent, such as `refresh()` or `didSelect(_:)`

Use Swift Testing and the feature mock. Do not add a mocking framework.

## 6. Link the product to the app

Add the new product to the `SampleAppiOS` target in `project.yml`:

```yaml
- package: SampleAppiOSModules
  product: FeatureProfile
```

Then regenerate the Xcode project. Do not edit `project.pbxproj` by hand:

```bash
xcodegen generate
```

## 7. Wire the feature in the app shell

In `App/AppContainer.swift`:

- Create the concrete repository, or reuse an existing one.
- Respect `-useMockData` the same way Home does if the feature loads data.
- Add a factory such as `makeProfileView()`.

In `App/RootView.swift`:

- Add a tab, or another shell-level destination, that shows the new view.
- Keep cross-feature navigation in the shell. Do not import one feature from another.

`SampleAppiOSApp` should keep creating a single `AppContainer`.

## 8. Verify

```bash
make format
make lint
make build
make test
```

Launch with mock data when you need a deterministic Home-style list:

```bash
xcrun simctl launch booted com.company.sampleappios -useMockData
```

## Done when

- The feature builds with Swift 6 strict concurrency and no warnings.
- ViewModel tests cover idle, success, failure, and each intent.
- Previews render without hitting the network.
- The app shell can open the new screen.
- `make lint`, `make build`, and `make test` succeed.
