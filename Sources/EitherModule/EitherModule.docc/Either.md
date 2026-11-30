# ``EitherModule/Either``

## Topics

### Creating a value

- ``left(_:)``
- ``right(_:)``
- ``init(_:)-(Left)``
- ``init(_:)-(Right)``

### Reading a side

- ``leftValue``
- ``rightValue``

### Folding into one value

- ``either(ifLeft:ifRight:)``

### Transforming a side

- ``mapLeft(_:)``
- ``mapRight(_:)``
- ``bimap(ifLeft:ifRight:)``
- ``flatMapLeft(_:)``
- ``flatMapRight(_:)``
