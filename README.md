# Flux Multi-Platform App

Swift app developed with TCA-oriented architecture and strict quality gates.
Supported platforms: iOS, tvOS, macOS.

## Project Structure

- App source: `Flux/code/Flux`
- Xcode project: `Flux/code/Flux.xcodeproj`
- Team conventions: `AGENT.md`
- Lint config: `.swiftlint.yml`
- Format config: `.swift-format`
- CI workflow: `.github/workflows/platform-quality.yml`

## Prerequisites

- macOS with Xcode installed
- Command line tools installed (`xcode-select --install`)
- Homebrew installed
- SwiftLint installed:

```bash
brew install swiftlint
```

## Quick Start (3 Minutes)

1. Open the project:

```bash
open Flux/code/Flux.xcodeproj
```

2. Select scheme `Flux`.
3. Run the app on a simulator/device for your target platform.

## Daily Development Commands

Use the root `Makefile`:

```bash
make lint
make format
make format-check
make build-ios
make build-tvos
make build-macos
make build-all
make build
make test
make quality
```

Command summary:

- `make lint`: runs `swiftlint --strict`
- `make format`: formats Swift files in-place
- `make format-check`: checks formatting without changes
- `make build-ios`: builds iOS target with code signing disabled
- `make build-tvos`: builds tvOS target with code signing disabled
- `make build-macos`: builds macOS target with code signing disabled
- `make build-all`: runs iOS + tvOS + macOS builds
- `make build`: alias of `make build-ios`
- `make test`: runs tests on iOS Simulator
- `make quality`: runs lint + format-check + iOS build + iOS test
- `make quality-all`: runs lint + format-check + all platform builds + iOS test

## Architecture Guidelines

- Default architecture is TCA-style unidirectional data flow.
- Current lightweight store implementation:
  - `Flux/code/Flux/FluxStore.swift`
- For full development conventions and required rules, read:
  - `AGENT.md`

## Pull Request Workflow

1. Create a branch using approved prefixes:
   - `feature/...`, `fix/...`, `refactor/...`, `chore/...`, `docs/...`
2. Run `make quality`.
3. Open a PR and fill all sections in:
   - `.github/pull_request_template.md`
4. Ensure CI checks pass before merge.

## Lint and Format Policy

- All Swift code must pass:
  - `swiftlint lint --strict --config .swiftlint.yml`
  - `xcrun swift-format lint --recursive Flux/code/Flux`
- `swiftlint:disable` must be narrowly scoped and justified.

## CI

GitHub Actions workflow:

- `.github/workflows/platform-quality.yml`

Jobs:

- `Lint and Format`
- `Build (iOS, tvOS, macOS)`
- `Test (iOS)`

## TCA Feature Template

To create new features, use:

- `docs/tca-feature-template.md`

This includes required files, reducer/view skeletons, and a test checklist.
