# ``Either``

A value that is one of two types, `left(Left)` or `right(Right)`.

## Overview

<A paragraph on the package's shape: its value types, its errors, how its modules divide.>

`import Either` imports every module. Each module also has its own documentation and can be
imported on its own.

```swift
import Either

let greeting = try Greeting(name: "Ada").formal().punctuated(with: "!")
print(greeting.text)  // Good day, Ada!
```

## Topics

### Modules

- ``/Greetings``
- ``/GreetingsUI``
