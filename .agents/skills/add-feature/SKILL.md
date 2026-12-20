---
name: add-feature
description: Adds a SampleAppiOS feature by copying the FeatureHome MVVM pattern, updating Package.swift, project.yml, AppContainer, and RootView, then running make format, lint, build, and test. Use when the user asks to add a feature, screen, or Feature module to this iOS app.
---

# Add a feature

Copy FeatureHome. Do not invent a new architecture.

## When to use

- The user asks to add a feature, tab, or screen
- The user asks to create a new `Feature*` target

## Workflow

1. Read [AGENTS.md](../../../AGENTS.md) and [docs/ADDING_A_FEATURE.md](../../../docs/ADDING_A_FEATURE.md).
2. Read the FeatureHome sources and tests as the template.
3. Follow the checklist in `docs/ADDING_A_FEATURE.md`:
   - Add package library and test targets
   - Add Core models and protocols if needed
   - Add Networking or Persistence implementations outside the feature
   - Add ViewModel, View, routes, and mock
   - Add previews and ViewModel tests
   - Link the product in `project.yml` and run `xcodegen generate`
   - Wire `AppContainer` and `RootView`
4. Keep feature modules dependent on `Core` and `DesignSystem` only.
5. Finish with:

```bash
make format
make lint
make build
make test
```

## Done when

- The new screen opens from the app shell
- ViewModel tests cover idle, success, failure, and each intent
- Previews use mocks and do not hit the network
- `make lint`, `make build`, and `make test` succeed

Report files touched, verification results, and anything left uncertain.
