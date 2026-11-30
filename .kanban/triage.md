# Either: triage charter

## What it is
Either is a Swift package holding one generic enum, `Either<Left, Right>`, whose value is one of
two types, with the operations to read and transform either side and the standard protocols it
adopts when both sides do. It is a clean-room rebuild of an `Either` module the owner used in an
earlier codebase: written fresh, never copied. It optimizes for a small, unsurprising API.

## In scope
- The `Either<Left, Right>` enum: its cases, initializers and the `leftValue` / `rightValue`
  accessors.
- Transformations: `either(ifLeft:ifRight:)`, `bimap`, `mapLeft`, `mapRight`, `flatMapLeft`,
  `flatMapRight`.
- Conditional conformances to standard-library and Foundation protocols when both sides conform
  (Equatable, Hashable, Comparable, Codable, Error, Identifiable, Sendable,
  CustomStringConvertible).
- Apple-only conformances: SwiftUI `View` and Combine `Publisher`, in modules that build empty on
  Linux.
- Conveniences beyond the earlier module (D8): `swapped`, `isLeft` / `isRight`, conversion to and
  from `Result`, and `Sequence` helpers such as partitioning `[Either]` into lefts and rights.
- Tests, mutation specs, WASI runs, DocC and the README for all of the above.
- Template upkeep (`just template-update`) and CI for this package.

## Not in scope
- N1. Copying code, tests, comments or docs from the earlier codebase's `Either` module. The
  project exists to be a clean-room rebuild; requests may cite that module's public API as the
  target, never its source.
- N2. Sums of three or more types (`Either3`, `OneOf`), or nested-Either helpers beyond
  `flatMap`. One type with two sides is the whole package.
- N3. A functional-programming toolkit (Functor/Monad protocols, `Validated`, `These`, `NonEmpty`,
  curried operators). Those belong in a different package, if anywhere.
- N4. Async pipelines and concurrency helpers. Afluent owns async work; Either stays a plain value.
- N5. App, server or UI features beyond letting an `Either` of two views be a view. A view library
  belongs elsewhere.
- N6. Conformances to third-party packages' protocols. Each would add a dependency to every
  adopter.

## Rules a request must fit
- Everything follows AGENTS.md's house rules: value types, Swift Testing, typed errors, no test-only
  hooks, generated build files never edited by hand.
- A conformance holds only when both `Left` and `Right` conform (`where Left: P, Right: P`), and
  must satisfy the protocol's semantic laws (Equatable's equivalence, Hashable's agreement with
  `==`, Comparable's strict total order), not just compile.
- Every core API builds and passes on Linux and wasm32-wasi; Apple-only code sits behind
  `#if canImport(...)` in its own module.
- Names come from the earlier module's public API or the literature (Haskell, Scala, Swift
  community packages); never invented.
- A README example is a test in `Tests/EitherTests`.

## Belongs elsewhere
- Async or streaming composition → Afluent.
- Template, build-system or CI-wide fixes → ProjectTemplate (github.com/Tyler-Keith-Thompson/ProjectTemplate).
- The earlier codebase's own `Either` module → not this project's to change.

## Kinds, labels and Ready
- feature: new API or conformance in scope above. bug: behavior that breaks a protocol law, a
  documented contract or a platform build. docs: README, DocC, doc comments. friction: tooling or
  workflow pain inside this repository.
- Ready needs: one change an agent can finish in a session, acceptance criteria a test or command
  can show, and no open question below left unanswered by it.

## Decisions
- D1. Module layout: core type and standard conformances in `EitherModule` (the type is `Either`,
  so the module takes the suffix); the SwiftUI `View` conformance in `EitherUI`; the Combine
  `Publisher` conformance in `EitherCombine`; the umbrella `Either` imports all three. Rejected:
  everything in one module under `#if canImport`, which breaks AGENTS.md's view-module rules.
- D2. The template's `Greetings` / `GreetingsUI` examples are removed once the real modules land.
- D3. No `--performance`: Either is not benchmarked hot-loop code, so nothing traps.
- D4. Comparable (owner, EITH-13): Either is Comparable when both sides are, every `left` sorting
  before every `right` and values on one side comparing as their side does, so the order is a
  strict total order. Rejected: comparing only within a side, as the earlier module did, and
  leaving Either not Comparable.
- D5. Codable (owner, EITH-14: "left wins"): Either is Codable when both sides are, untagged. It
  encodes the value present as itself, and decodes as `Left` first, then as `Right`, so data that
  decodes as both sides comes back a `left`. Rejected: a keyed format (`{"left": …}`), which the
  answer's precedence rule makes unnecessary.
- D6. Mixed-side operators (owner, EITH-15: "Left wins"): Either keeps the operators that compare
  it with a bare side value (`either == someLeft`, `either < someRight`). When `Left == Right`
  the bare value is taken as a left. Rejected: dropping them over the ambiguity.
- D7. Compatibility (owner, EITH-16): source compatibility with the earlier module is not a goal.
  The API may diverge from it where Swift conventions suggest (typed throws in place of
  `rethrows`, say); its public API stays a reference for names and scope, never a contract.
- D8. API beyond the earlier module (owner, EITH-17): wanted. `swapped`, `isLeft` / `isRight`,
  `Result` conversions and `Sequence` helpers are in scope, named from the literature. N2 and N3
  still hold: no three-way sums and no functional-programming toolkit.

## Open questions
- None.
