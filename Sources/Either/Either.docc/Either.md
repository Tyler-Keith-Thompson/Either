# ``Either``

A value that is one of two types, `left(Left)` or `right(Right)`.

## Overview

<A paragraph on the package's shape: its value types, its errors, how its modules divide.>

`import Either` imports every module. Each module also has its own documentation and can be
imported on its own.

```swift
import Either

let count = Either<Int, String>(3)
print(count.leftValue as Any)   // Optional(3)
print(count.rightValue as Any)  // nil
```

## Topics

### Modules

- ``/EitherModule``
- ``/EitherUI``
- ``/EitherCombine``
