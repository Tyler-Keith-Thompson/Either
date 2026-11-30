extension Either: CustomStringConvertible where Left: CustomStringConvertible, Right: CustomStringConvertible {
    /// The description of the value present, with nothing added for its side.
    ///
    /// ```swift
    /// String(describing: Either<Int, String>("a"))  // "a"
    /// ```
    public var description: String {
        switch self {
        case .left(let value): value.description
        case .right(let value): value.description
        }
    }
}
