---
name: ios-code-review
description: Reviews SampleAppiOS changes against AGENTS.md, architecture, and FeatureHome, then runs make lint and, when behavior may have changed, make build and make test. Use when the user asks for a code review, PR review, standards check, or to verify lint and tests for this iOS app.
---

# iOS code review

Review this repository against its own rules. Do not invent a second rulebook.

## When to use

- The user asks for a code review, standards check, or PR review
- The user asks whether a change follows MVVM, architecture, or Definition of Done
- The user asks to run lint, build, or tests as part of a review

## Workflow

1. Read [AGENTS.md](../../../AGENTS.md), [docs/ARCHITECTURE.md](../../../docs/ARCHITECTURE.md), and the FeatureHome sources.
2. Inspect the diff, or the files the user named. Prefer `git diff` and `git status`.
3. Check the review points below.
4. Run the verify gates.
5. Report findings. Do not fix issues unless the user asks.

## Review points

- Views stay layout-only. ViewModels are `@MainActor @Observable` and expose `ViewState`.
- No `ObservableObject`, `@Published`, `@StateObject`, or `@ObservedObject` in new code.
- Feature modules import `Core` and `DesignSystem` only. They do not import Networking or Persistence.
- New feature code lives in the package. `App/` stays wiring.
- No hand-edited `project.pbxproj`. Project-level changes go through `project.yml`.
- Swift 6 concurrency: no unexplained `@unchecked Sendable`, no `print`, no silent `try?`.
- New views have previews that use mocks. New ViewModel logic has Swift Testing coverage.
- DesignSystem tokens are used instead of hard-coded colors or magic numbers.

## Verify gates

Always run:

```bash
make lint
```

If the change can affect compile or runtime behavior, also run:

```bash
make build
make test
```

If a command cannot run, say what was skipped and why.

## Report format

List findings highest severity first:

| Severity | Location | Finding |
| --- | --- | --- |
| High | `path/File.swift:12` | What is wrong and which rule it breaks |

Then report:

- `make lint` result
- `make build` result, if run
- `make test` result, if run
- Anything that could not be verified

If there are no issues, say so and still include the gate results.
