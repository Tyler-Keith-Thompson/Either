extension Either {
    /// The value of whichever closure matches the side present.
    ///
    /// Only the closure for the side present runs; the other is never called.
    ///
    /// ```swift
    /// let count = Either<Int, String>("three")
    /// count.either(ifLeft: { $0 }, ifRight: { $0.count })  // 5
    /// ```
    ///
    /// - Parameters:
    ///   - ifLeft: The closure to run on a left value.
    ///   - ifRight: The closure to run on a right value.
    /// - Returns: What the closure that ran returned.
    /// - Throws: Whatever error the closure that ran throws.
    public func either<Value, Failure: Error>(
        ifLeft: (Left) throws(Failure) -> Value,
        ifRight: (Right) throws(Failure) -> Value
    ) throws(Failure) -> Value {
        // Typed throws in place of `rethrows`: a non-throwing pair of closures infers
        // `Failure == Never`, so the call needs no `try`, and a throwing pair keeps its error type.
        switch self {
        case .left(let value): try ifLeft(value)
        case .right(let value): try ifRight(value)
        }
    }
}
