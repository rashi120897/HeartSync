# SampleAppiOS

SwiftUI + MVVM iOS sample app. Minimum iOS 17.0. Swift 6 with strict concurrency checking.

## Setup

1. Install Xcode 26 or later.
2. Install command-line tools:

```bash
brew install swiftlint xcbeautify
```

`swift-format` ships with the Xcode toolchain. `xcodegen` is optional and only needed if you change [project.yml](project.yml).

3. Open the project:

```bash
open SampleAppiOS.xcodeproj
```

Select the `SampleAppiOS` scheme and an iPhone 17 simulator.

4. Optional: copy `App/Config/Secrets.example.xcconfig` to `App/Config/Secrets.xcconfig` if you need local secrets. Do not commit `Secrets.xcconfig`.

## Make targets

| Target | Description |
| --- | --- |
| `make build` | Build the app for the iPhone 17 simulator |
| `make test` | Run app unit/UI tests and SampleAppiOSModules package tests |
| `make lint` | Run SwiftLint (`--strict`) and `swift format lint` |
| `make format` | Apply `swift format` in place |

Build, test, and lint commands match [AGENTS.md](AGENTS.md).

## Documentation

- [Bootstrap summary](BOOTSTRAP_SUMMARY.md): what each phase delivered and what is ready
- [Architecture](docs/ARCHITECTURE.md): modules, dependency rules, MVVM, and data flow
- [Adding a feature](docs/ADDING_A_FEATURE.md): checklist that copies the FeatureHome pattern

## AI-assisted development

- [AGENTS.md](AGENTS.md): always-on project rules for any coding agent
- `.cursor/rules/architecture.mdc`: module boundaries, always applied in Cursor
- `.cursor/rules/mvvm-swiftui.mdc`: View and ViewModel conventions for matching Swift files
- `.agents/skills/ios-code-review/SKILL.md`: review a change, then run lint, build, and test
- `.agents/skills/add-feature/SKILL.md`: add a feature by copying FeatureHome

In Cursor, ask for a review or type `/ios-code-review`. Ask to add a feature or type `/add-feature`.

## CI

GitHub Actions runs on pull requests and `main`. The workflow selects Xcode 26.5, then runs `make lint`, `make build`, and `make test` on an iPhone 17 simulator.

## Project generation

[project.yml](project.yml) is the source of truth for project-level settings. Do not hand-edit `SampleAppiOS.xcodeproj/project.pbxproj`. After changing `project.yml`:

```bash
xcodegen generate
```
