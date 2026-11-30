// The error goes on the left, as in Haskell's and Scala's Either, so `Either<Failure, Success>`
// and `Result<Success, Failure>` hold the same values. Either's initializer takes a label: an
// unlabeled `Either(result)` with its sides inferred would match `init(_: Right)` and wrap the
// whole Result as a right. Result's has no initializer to collide with, so it stays unlabeled.

extension Either where Left: Error {
    /// A left of a failure's error, or a right of a success's value.
    ///
    /// ```swift
    /// Either(result: Result<Int, CancellationError>.success(1))  // .right(1)
    /// ```
    ///
    /// - Parameter result: The result to convert.
    public init(result: Result<Right, Left>) {
        switch result {
        case .success(let value): self = .right(value)
        case .failure(let error): self = .left(error)
        }
    }
}

extension Result {
    /// A failure of a left's error, or a success of a right's value.
    ///
    /// ```swift
    /// Result(Either<CancellationError, Int>.right(1))  // .success(1)
    /// ```
    ///
    /// - Parameter either: The Either to convert, its error on the left.
    public init(_ either: Either<Failure, Success>) {
        switch either {
        case .left(let error): self = .failure(error)
        case .right(let value): self = .success(value)
        }
    }
}
