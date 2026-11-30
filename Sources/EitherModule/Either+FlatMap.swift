extension Either {
    /// The Either a left value's transform returns, or the right value unchanged.
    ///
    /// The transform may return either side, so a left can become a right.
    ///
    /// ```swift
    /// let count = Either<Int, String>(-1)
    /// count.flatMapLeft { $0 < 0 ? .right("negative") : .left($0) }  // .right("negative")
    /// ```
    ///
    /// - Parameter transform: The closure to run on a left value; it is never called on a right.
    /// - Returns: What `transform` returned, or this right.
    /// - Throws: Whatever error `transform` throws.
    public func flatMapLeft<NewLeft, Failure: Error>(
        _ transform: (Left) throws(Failure) -> Either<NewLeft, Right>
    ) throws(Failure) -> Either<NewLeft, Right> {
        switch self {
        case .left(let value): try transform(value)
        case .right(let value): .right(value)
        }
    }

    /// The Either a right value's transform returns, or the left value unchanged.
    ///
    /// The transform may return either side, so a right can become a left.
    ///
    /// ```swift
    /// let word = Either<Int, String>("")
    /// word.flatMapRight { $0.isEmpty ? .left(0) : .right($0) }  // .left(0)
    /// ```
    ///
    /// - Parameter transform: The closure to run on a right value; it is never called on a left.
    /// - Returns: What `transform` returned, or this left.
    /// - Throws: Whatever error `transform` throws.
    public func flatMapRight<NewRight, Failure: Error>(
        _ transform: (Right) throws(Failure) -> Either<Left, NewRight>
    ) throws(Failure) -> Either<Left, NewRight> {
        switch self {
        case .left(let value): .left(value)
        case .right(let value): try transform(value)
        }
    }
}
