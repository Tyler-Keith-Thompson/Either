# ``EitherModule``

The `Either` enum: a value that is one of two types, a left or a right.

## Overview

An ``Either`` holds exactly one value, a `Left` or a `Right`. Build one from a value of
either type, read a side back as an optional, and transform one side or both without unwrapping.

```swift
import EitherModule

let input = Either<Int, String>("forty-two")
let length = input.mapRight { $0.count }  // .right(9)
let summary = length.either(ifLeft: { "the number \($0)" }, ifRight: { "\($0) letters" })
// "9 letters"
```

Neither side means success or failure. When both sides conform to a standard protocol
(Equatable, Hashable, Comparable, Codable, Error, Identifiable, Sendable), the Either conforms
too. Every Either is CustomStringConvertible, describing the value it holds.

## Topics

### The type

- ``Either``

### Working with many values

- ``PartitionedEithers``
