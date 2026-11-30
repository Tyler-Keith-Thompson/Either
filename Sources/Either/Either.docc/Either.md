# ``Either``

A value that is one of two types, `left(Left)` or `right(Right)`.

## Overview

The package holds one value type, `Either`, an enum with a case for each side,
and the operations to read and transform it. It throws nothing of its own: a transform whose
closure throws passes that error on unchanged. The core type and its standard-library conformances
live in ``/EitherModule``, which builds on every platform, Linux and WebAssembly included. The
SwiftUI `View` conformance lives in ``/EitherUI`` and the Combine `Publisher` conformance in
``/EitherCombine``; both build empty where their framework is missing.

`import Either` imports every module. Each module also has its own documentation and can be
imported on its own.

## Topics

### Modules

- ``/EitherModule``
- ``/EitherUI``
- ``/EitherCombine``
