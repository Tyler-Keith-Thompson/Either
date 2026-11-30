/// A value that is one of two types: a `Left` or a `Right`.
///
/// Neither side means success or failure.
///
/// ```swift
/// let count = Either<Int, String>(3)
/// count.leftValue   // 3
/// count.rightValue  // nil
/// ```
public enum Either<Left, Right> {
    /// A value of the left type.
    case left(Left)
    /// A value of the right type.
    case right(Right)

    /// A left value.
    ///
    /// - Parameter value: The value to wrap as ``left(_:)``.
    public init(_ value: Left) {
        self = .left(value)
    }

    /// A right value.
    ///
    /// - Parameter value: The value to wrap as ``right(_:)``.
    public init(_ value: Right) {
        self = .right(value)
    }

    /// The left value, or `nil` when this is a ``right(_:)``.
    public var leftValue: Left? {
        guard case .left(let value) = self else { return nil }
        return value
    }

    /// The right value, or `nil` when this is a ``left(_:)``.
    public var rightValue: Right? {
        guard case .right(let value) = self else { return nil }
        return value
    }
}

extension Either: Sendable where Left: Sendable, Right: Sendable {}

// Synthesized: a left and a right are never equal, even holding equal values of one type, and
// the hash combines the case with its value. Synthesis needs the extension in this file.
extension Either: Equatable where Left: Equatable, Right: Equatable {}

extension Either: Hashable where Left: Hashable, Right: Hashable {}

// Synthesized: cases compare in declaration order, so every left sorts before every right, and
// two values on one side compare as that side does. That is a strict total order when both sides
// have one.
extension Either: Comparable where Left: Comparable, Right: Comparable {}
