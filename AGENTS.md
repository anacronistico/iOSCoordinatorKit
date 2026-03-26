# AGENTS.md

This document defines how future contributors and coding agents should evolve `CoordinatorKit`.

## Project Intent

`CoordinatorKit` is a UIKit-first Swift Package that provides a base coordinator architecture for iOS applications.

The package must remain:

- small
- explicit
- actor-safe
- UIKit-focused
- compatible with Swift 6

Avoid turning it into a generic navigation framework too early.

## Core Rules

### 1. UIKit navigation stays on the main actor

All coordinator types and navigation APIs should remain `@MainActor` unless there is a very strong and documented reason not to.

Do not move UIKit operations into detached tasks or background executors.

### 2. Prefer simple coordinator responsibilities

A coordinator should:

- start a flow
- own navigation decisions
- retain active child coordinators
- release child coordinators when the flow ends

A coordinator should not become:

- a view model
- a dependency container
- a service locator
- a view controller factory with excessive business logic

### 3. Keep feature flows isolated

New feature coordinators should preferably inherit from `FeatureCoordinator<Output>` or `BaseCoordinator`.

Each feature coordinator should represent a bounded flow with a clear input/output contract.

### 4. Navigation primitives should stay consistent

If new navigation APIs are introduced, they should remain coherent with the existing surface:

- `setRoot`
- `push`
- `pop`
- `present`
- `dismiss`

Do not introduce multiple competing abstractions for the same operation.

### 5. Swift 6 compatibility is a hard requirement

When adding new code:

- respect actor isolation
- avoid unsafe concurrency escapes
- prefer explicit annotations over implicit behavior
- keep public APIs understandable under strict concurrency checking

## Recommended Structure

When the package grows, prefer this kind of organization:

- `Coordinator.swift` for the public protocol
- `BaseCoordinator.swift` for shared coordinator behavior
- `AppCoordinator.swift` for application bootstrap
- `FeatureCoordinator.swift` for bounded feature flows
- separate files for optional route or factory abstractions

Do not split the code into many tiny files unless that improves clarity.

## Child Coordinator Lifecycle

This package relies on parent coordinators strongly retaining child coordinators while a flow is active.

When extending lifecycle behavior:

- always ensure child coordinators are retained during the flow
- always provide a clear release point when the flow completes
- never leave cleanup implicit if it can cause leaks or zombie flows

If a new abstraction changes lifecycle semantics, document it in `README.md`.

## API Design Guidance

Public APIs should be:

- small
- composable
- unsurprising

Prefer:

- typed outputs
- focused methods
- narrow protocol requirements

Avoid:

- premature generics
- heavy type erasure
- route systems that are more complex than the flows they model

## Documentation Expectations

When changing package behavior:

- update `README.md`
- keep examples aligned with real APIs
- document any new architectural rule in this file if it affects future contributors

If a change alters public behavior and is not documented, the work is incomplete.

## Example App Structure

The example app may use a feature-oriented structure when it improves clarity.

For example, it is acceptable to organize the sample as:

- `Core/` for application bootstrap
- `Features/<FeatureName>/Coordinator/`
- `Features/<FeatureName>/Pages/`

The example should remain small, but it should also clearly demonstrate how bounded flows map to bounded coordinator ownership.

## Testing Guidance

When testing support is added, prioritize:

- lifecycle tests for child coordinator retention and cleanup
- navigation behavior tests with spies or test doubles
- output propagation tests for `FeatureCoordinator`

Avoid tests that require real UIKit presentation unless strictly necessary.

## Preferred Evolution Path

Safe next steps for this package:

- add a routing abstraction only if it simplifies real flows
- add test doubles for navigation
- add sample feature coordinators
- add factory protocols for view controller creation when a concrete app needs them

Less desirable early additions:

- abstracting over UIKit and SwiftUI at the same time
- adding dependency injection infrastructure inside the package
- introducing a DSL before concrete usage patterns exist

## Editing Rules

When updating this project:

- use ASCII by default
- keep public naming clear and UIKit-aligned
- prefer additive, reviewable changes
- do not remove or rewrite architecture without updating the docs

If you introduce a non-obvious tradeoff, explain it in the commit or in the final summary for the user.
