# Either

Either gives Swift one generic enum, `Either<Left, Right>`, whose value is one of two types:
`left(Left)` or `right(Right)`. Use it wherever code handles two kinds of value in one place (two
response shapes, two kinds of error, a view that shows one of two things). It reads and
transforms either side (`leftValue`, `rightValue`, `either(ifLeft:ifRight:)`, `bimap`, `mapLeft`,
`mapRight`, `flatMapLeft`, `flatMapRight`), and is Equatable, Hashable, Comparable, Codable, an
Error, Identifiable, Sendable, a SwiftUI `View` or a Combine `Publisher` whenever both of its
sides are.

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

let count = Either<Int, String>(3)
print(count.leftValue as Any)   // Optional(3)
print(count.rightValue as Any)  // nil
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
