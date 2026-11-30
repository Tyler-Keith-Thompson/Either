# Either

Either gives Swift one generic enum, `Either<Left, Right>`, whose value is one of two types:
`left(Left)` or `right(Right)`. Use it where code handles two kinds of value in one place: two
response shapes, two kinds of error, a view that shows one of two things. It reads and transforms
either side (`leftValue`, `rightValue`, `isLeft`, `either(ifLeft:ifRight:)`, `bimap`, `mapLeft`,
`mapRight`, `flatMapLeft`, `flatMapRight`, `swapped`), converts to and from `Result`, and splits a
sequence of Eithers by side (`PartitionedEithers`). Every Either describes itself as the value it
holds. When both sides are Equatable, Hashable, Comparable (every left sorting first), Codable
(decoding as a left first), an Error, Identifiable or Sendable, so is the Either, and on Apple
platforms it is a SwiftUI `View` or a Combine `Publisher` when both sides are.

[Documentation](https://tyler-keith-thompson.github.io/Either/documentation/)

## Installation

Either requires Swift 6.4 and supports macOS 15, iOS 18, tvOS 18, watchOS 11 and visionOS 2
or later.

```swift
dependencies: [
    .package(url: "https://github.com/Tyler-Keith-Thompson/Either", from: "0.0.1"),
],
```

Then add a product to your target, either the umbrella or individual modules:

```swift
.target(name: "MyApp", dependencies: [
    .product(name: "Either", package: "Either"),
    // or, for example:
    // .product(name: "EitherModule", package: "Either"),
]),
```

## Usage

Every example here is a test in `Tests/EitherTests`, so it cannot drift from the code.

```swift
import Either

let input = Either<Int, String>("forty-two")
let length = input.mapRight { $0.count }  // .right(9)
let summary = length.either(ifLeft: { "the number \($0)" }, ifRight: { "\($0) letters" })
print(summary)  // 9 letters
```

## Modules

| Module | Holds |
|---|---|
| `EitherModule` | `Either`: a value that is one of two types, `left` or `right` |
| `EitherUI` | `Either` as a SwiftUI `View` when both sides are views, on Apple platforms |
| `EitherCombine` | `Either` as a Combine `Publisher` when both sides are publishers of the same output and failure, on Apple platforms |

## Development

Bazel is the development build; SwiftPM is the published package. Both are generated from
`scripts/modules.py`.

| Command | Does |
|---|---|
| `just test` | Build and run every test |
| `just verify` | The tests under Bazel and under SwiftPM |
| `just modules` | Regenerate `Package.swift` and every `BUILD.bazel` |
| `just docs` | The DocC site into `.build/docs` |
| `just lint` | SwiftLint and a11y-check over every first-party target |
| `just record-snapshots` | Every snapshot reference, re-recorded into the workspace |
| `just generate` | An Xcode project from the Bazel graph, in `xcode/` |

`AGENTS.md` describes the layout, the workflow and the house rules; `docs/agents/` holds its
step-by-step how-tos.

## License

Apache 2.0. See `LICENSE`.
