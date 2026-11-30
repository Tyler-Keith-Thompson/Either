extension Either {
    /// Whether this is a left.
    public var isLeft: Bool {
        guard case .left = self else { return false }
        return true
    }

    /// Whether this is a right.
    public var isRight: Bool {
        guard case .right = self else { return false }
        return true
    }

    /// The same value on the other side: a left becomes a right, and a right a left.
    ///
    /// ```swift
    /// Either<Int, String>(3).swapped  // Either<String, Int>.right(3)
    /// ```
    public var swapped: Either<Right, Left> {
        switch self {
        case .left(let value): .right(value)
        case .right(let value): .left(value)
        }
    }
}
