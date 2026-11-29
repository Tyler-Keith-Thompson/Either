extension Either {
    /// The same side, its value transformed by that side's closure.
    ///
    /// Only the closure for the side present runs.
    ///
    /// ```swift
    /// let count = Either<Int, String>(3)
    /// count.bimap(ifLeft: { $0 * 2 }, ifRight: { $0.count })  // .left(6)
    /// ```
    ///
    /// - Parameters:
    ///   - ifLeft: The closure to run on a left value.
    ///   - ifRight: The closure to run on a right value.
    /// - Returns: A left of what `ifLeft` returned, or a right of what `ifRight` returned.
    /// - Throws: Whatever error the closure that ran throws.
    public func bimap<NewLeft, NewRight, Failure: Error>(
        ifLeft: (Left) throws(Failure) -> NewLeft,
        ifRight: (Right) throws(Failure) -> NewRight
    ) throws(Failure) -> Either<NewLeft, NewRight> {
        switch self {
        case .left(let value): .left(try ifLeft(value))
        case .right(let value): .right(try ifRight(value))
        }
    }

    /// A left value transformed, or the right value unchanged.
    ///
    /// ```swift
    /// Either<Int, String>(3).mapLeft { $0 * 2 }      // .left(6)
    /// Either<Int, String>("three").mapLeft { $0 * 2 }  // .right("three")
    /// ```
    ///
    /// - Parameter transform: The closure to run on a left value; it is never called on a right.
    /// - Returns: A left of what `transform` returned, or this right.
    /// - Throws: Whatever error `transform` throws.
    public func mapLeft<NewLeft, Failure: Error>(
        _ transform: (Left) throws(Failure) -> NewLeft
    ) throws(Failure) -> Either<NewLeft, Right> {
        switch self {
        case .left(let value): .left(try transform(value))
        case .right(let value): .right(value)
        }
    }

    /// A right value transformed, or the left value unchanged.
    ///
    /// ```swift
    /// Either<Int, String>("three").mapRight { $0.count }  // .right(5)
    /// Either<Int, String>(3).mapRight { $0.count }        // .left(3)
    /// ```
    ///
    /// - Parameter transform: The closure to run on a right value; it is never called on a left.
    /// - Returns: A right of what `transform` returned, or this left.
    /// - Throws: Whatever error `transform` throws.
    public func mapRight<NewRight, Failure: Error>(
        _ transform: (Right) throws(Failure) -> NewRight
    ) throws(Failure) -> Either<Left, NewRight> {
        switch self {
        case .left(let value): .left(value)
        case .right(let value): .right(try transform(value))
        }
    }
}
