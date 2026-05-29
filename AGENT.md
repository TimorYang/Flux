# AGENT.md

This document defines the shared development rules for this project. All human developers and AI agents should follow it.

Platform scope for this repository: iOS, tvOS, macOS.

## 1. Goals and Principles

- Goal: Deliver features with maintainability, testability, and long-term evolvability as top priorities.
- Architecture: Use TCA (The Composable Architecture) by default.
- Principles:
  - Unidirectional data flow
  - Explicit state management
  - Predictable side effects
  - Small, incremental, always-runnable changes
  - Multi-platform compatibility (iOS, tvOS, macOS) by default

## 2. Architecture Conventions (TCA)

### 2.1 Core Structure

Each feature module should include:

- `State`: The complete state for the feature
- `Action`: User events, system events, and internal events
- `Reducer`: Pure state transition logic
- `Effect`: Async tasks and side effects (network, disk, timers, etc.)
- `View`: Renders state and sends actions; does not directly mutate business state

### 2.2 Data Flow Rules

- Follow the unidirectional loop: `View -> Action -> Reducer -> State -> View`.
- Do not place business branching logic in Views (light presentation logic is fine).
- Do not mutate state across layers directly (for example, child Views mutating parent business objects).

### 2.3 Feature Boundaries

- Treat each screen or complex component as an independent Feature.
- Cross-feature communication should go through parent composition and action routing.
- Shared capabilities should be provided via dependency injection, not global mutable singleton business state.

## 3. Directory and Naming Conventions

The structure below is recommended and can evolve, but naming semantics must stay consistent.

- `Features/`
  - `HomeFeature/`
    - `HomeFeature.swift` (State/Action/Reducer)
    - `HomeView.swift`
  - `NodesFeature/`
  - `ToolsFeature/`
  - `ProfileFeature/`
- `Core/`
  - `Models/`
  - `Clients/` (API/persistence/system capabilities)
  - `Extensions/`
- `Shared/`
  - `UIComponents/`
  - `Theme/`

Naming rules:

- Feature types use the `Feature` suffix.
- Action enums use the name `Action`.
- State structs use the name `State`.
- Reducer filenames should match feature names.

## 4. Code Style and Implementation Constraints

- Put business changes in Reducers first; do not mutate business state from Views.
- Keep Action granularity readable and traceable; avoid over-combining actions.
- Effects must be cancellable when needed (provide cancellation IDs as appropriate).
- Long-running tasks should return explicit success/failure actions.
- Errors must be reflected in state; do not only `print` and swallow.

Prohibited:

- Making network requests in Views and directly mutating models.
- Scattering non-testable business logic inside `onAppear`/`task` closures.
- Introducing unconstrained global mutable state.

## 5. Swift Standards and Lint Policy

### 5.1 Baseline Standards

- Follow the Swift API Design Guidelines for naming and API clarity.
- Follow the Airbnb Swift Style Guide direction for readability-first conventions.
- Keep rules machine-enforced whenever possible (lint/format > manual review-only rules).

### 5.2 Required Tooling

- `swift-format` for formatting.
- `SwiftLint` for style and static rule enforcement.
- Local and CI runs must use the same config files committed in the repository root.

### 5.3 Mandatory Lint/Format Commands

- `swift-format` must run before commit for changed Swift files.
- `swiftlint lint` must pass before commit.
- CI must fail on lint errors and test failures.

### 5.4 SwiftLint Configuration Policy

- Use a checked-in `.swiftlint.yml` as the single source of truth.
- Start from a strict baseline and explicitly document every disabled rule with rationale.
- Recommended policy:
  - Keep `force_cast`, `force_try`, `todo`, and `unused_import` as errors.
  - Set `line_length` with both warning and error thresholds.
  - Add `opt_in_rules` selectively and keep the list explicit.
- Temporary `swiftlint:disable` comments are allowed only with a short justification comment and the narrowest possible scope.

### 5.5 CI Gate Rules

- Required PR checks:
  - Build (iOS, tvOS, macOS)
  - Tests (at least iOS in CI; tvOS/macOS when dedicated test targets exist)
  - Lint
  - Format check
- Do not merge PRs with failing quality gates.
- Protect `main` with required status checks.

### 5.6 Xcode Integration

- Add SwiftLint either via build tool plugin or Run Script phase.
- If using Run Script, ensure project settings support the script execution model used by SwiftLint.
- Keep local developer setup instructions in `README` so lint behavior is reproducible.

## 6. Testing Strategy

### 6.1 Required Coverage

- Reducer state transitions
- Critical side-effect trigger paths
- Error paths (retry, empty state, timeout)

### 6.2 Test Requirements

- Any new business logic must include at least minimal usable tests.
- Bug fixes should include regression tests before or along with implementation changes.
- Test names should express Given-When-Then semantics.

## 7. Commit and PR Workflow

- Commit in small steps: each commit should focus on one type of change (feature, refactor, tests).
- Commit messages should include:
  - What changed
  - Why it changed
  - How it was validated
- PRs should include at least:
  - Scope summary
  - Risk points
  - Rollback plan (if applicable)

### 7.1 Branch Naming

- Use the following branch prefixes:
  - `feature/<short-description>`
  - `fix/<short-description>`
  - `refactor/<short-description>`
  - `chore/<short-description>`
  - `docs/<short-description>`

### 7.2 Commit Message Convention

- Prefer Conventional Commits:
  - `feat: ...`
  - `fix: ...`
  - `refactor: ...`
  - `test: ...`
  - `docs: ...`
  - `chore: ...`
- Keep the subject concise and imperative.

### 7.3 PR Template Requirements

Every PR must include:

- Background / Problem
- Proposed Solution
- Risk Assessment
- Validation Steps (exact commands and/or screenshots if UI changes)
- Rollback Plan

## 8. Definition of Done (DoD)

A change is considered done only when all conditions below are met:

- `swiftlint lint --strict --config .swiftlint.yml` passes.
- `xcrun swift-format lint --recursive Flux/code/Flux` passes.
- Build passes for all supported platforms: iOS, tvOS, macOS.
- Tests pass for affected modules; iOS tests are required in CI, and tvOS/macOS tests are required when dedicated test targets exist.
- New behavior includes tests, or the PR explicitly documents why tests are not added.
- Documentation is updated when behavior, architecture, or workflow changes.
- No unresolved TODOs are introduced without a linked tracking issue.

## 9. TCA Feature Template and Boundaries

### 9.1 Required Feature Files

For each new feature, create:

- `<FeatureName>Feature.swift` (State/Action/Reducer)
- `<FeatureName>View.swift`
- `<FeatureName>Client.swift` (if external dependency is needed)
- `<FeatureName>Tests.swift`

### 9.2 Reducer Composition Rules

- Parent features compose child reducers explicitly.
- Child features do not import parent feature internals.
- Shared logic must be extracted into `Core`/`Shared`, not copied between reducers.

## 10. Dependency Injection Contract

### 10.1 Environment Variants

Every non-trivial dependency should define:

- `live` implementation
- `test` implementation
- `preview` implementation (when useful for SwiftUI previews)

### 10.2 Naming and Placement

- Place dependency clients in `Core/Clients` or feature-local client files.
- Use consistent naming: `<Domain>Client`.
- Do not instantiate networking/storage services directly in Views or Reducers.

## 11. Navigation State Policy

- Model navigation in state, not as implicit View-only behavior.
- Recommended conventions:
  - Optional child state for sheet/full-screen presentation.
  - Enum-based destination state when multiple destinations are possible.
  - Route all navigation events through Actions.
- Dismissal side effects must be testable.

## 11.1 Multi-Platform UI Policy

- Feature state and reducer logic should be platform-agnostic unless platform behavior truly differs.
- Platform-specific UI adaptations must be isolated in Views or dedicated platform extensions.
- Use conditional compilation (`#if os(iOS)`, `#if os(tvOS)`, `#if os(macOS)`) only for platform-specific APIs.
- Avoid duplicating business logic across platform targets.

## 12. Lint Exception Process

- `swiftlint:disable` is allowed only when:
  - Scope is minimal (`next`, `this`, or narrow region), and
  - A short justification comment is present.
- For long-lived exceptions, add a tracking issue and reference it in code.
- Broad file-level or project-wide disable rules require explicit PR discussion.

## 13. Version Pinning and Toolchain Policy

- Keep Xcode, Swift, SwiftLint, and swift-format versions explicit in CI.
- When upgrading toolchain/lint versions:
  - Use a dedicated PR.
  - Document rule/output changes.
  - Run full build + test + lint before merge.
- Avoid mixing feature work with major tooling upgrades in the same PR.

## 14. AI Agent Collaboration Rules

- Read context before editing; avoid blind changes.
- State assumptions before edits, and describe impact after edits.
- Preserve existing style and conventions; avoid unrelated refactors.
- Do not modify files unrelated to the current task unless explicitly requested.
- If a potentially destructive operation is needed, pause and confirm first.

## 15. Current Project Conventions (Flux)

- The project currently uses a lightweight TCA-style store:
  - `Flux/code/Flux/FluxStore.swift`
- Planned evolution path:
  1. Split tab-level state into independent Features.
  2. Introduce the official TCA package and replace the lightweight store.
  3. Add unit tests for critical Reducers.

## 16. Decision Priority

If rules conflict, apply priorities in this order:

1. Correctness and stability
2. Maintainability and testability
3. Consistency and readability
4. Performance optimization (with measurable evidence)

## 17. Reference Repositories

- Swift API Design Guidelines:
  - https://www.swift.org/documentation/api-design-guidelines/
- Airbnb Swift Style Guide:
  - https://github.com/airbnb/swift
- SwiftLint:
  - https://github.com/realm/SwiftLint
- Point-Free TCA repository (CI and format workflow reference):
  - https://github.com/pointfreeco/swift-composable-architecture

---

If this specification is updated, include in the PR: “before/after/reason/impact scope”.
