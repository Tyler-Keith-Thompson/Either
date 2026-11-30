extension Either: CustomStringConvertible {
    /// The description of the value present, as `String(describing:)` gives it, with nothing
    /// added for its side.
    ///
    /// ```swift
    /// String(describing: Either<Int, String>("a"))  // "a"
    /// ```
    public var description: String {
        switch self {
        case .left(let value): String(describing: value)
        case .right(let value): String(describing: value)
        }
    }
}
