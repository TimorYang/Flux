# TCA Feature Template

Use this template when creating a new feature.

## Required Files

- `Features/<FeatureName>Feature/<FeatureName>Feature.swift`
- `Features/<FeatureName>Feature/<FeatureName>View.swift`
- `Features/<FeatureName>Feature/<FeatureName>Client.swift` (if dependency needed)
- `Features/<FeatureName>Feature/<FeatureName>Tests.swift`

## Skeleton

```swift
import ComposableArchitecture
import SwiftUI

@Reducer
struct <FeatureName>Feature {
  @ObservableState
  struct State: Equatable {
    // Add feature state
  }

  enum Action: Equatable, BindableAction {
    case binding(BindingAction<State>)
    case onAppear
    case response(TaskResult<Void>)
    // Add user/system/internal actions
  }

  @Dependency(\.<featureName>Client) var client

  var body: some ReducerOf<Self> {
    BindingReducer()

    Reduce { state, action in
      switch action {
      case .binding:
        return .none

      case .onAppear:
        return .run { send in
          await send(.response(TaskResult { }))
        }

      case .response(.success):
        return .none

      case let .response(.failure(error)):
        // Map error into state
        _ = error
        return .none
      }
    }
  }
}
```

## View Skeleton

```swift
import ComposableArchitecture
import SwiftUI

struct <FeatureName>View: View {
  @Bindable var store: StoreOf<<FeatureName>Feature>

  var body: some View {
    VStack {
      Text("<FeatureName>")
    }
    .onAppear { store.send(.onAppear) }
  }
}
```

## Test Skeleton

```swift
import ComposableArchitecture
import XCTest

@MainActor
final class <FeatureName>Tests: XCTestCase {
  func testOnAppearSuccess() async {
    let store = TestStore(initialState: .init()) {
      <FeatureName>Feature()
    }

    await store.send(.onAppear)
    await store.receive(\.response.success)
  }
}
```

## Checklist

- State is minimal and explicit.
- Actions are traceable and named by intent.
- Side effects are cancellable when needed.
- Errors are represented in state.
- Reducer behavior is covered by tests.
