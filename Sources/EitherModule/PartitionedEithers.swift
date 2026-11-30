/// A sequence of Eithers split by side: its lefts and its rights, each in input order.
///
/// ```swift
/// let parsed: [Either<String, Int>] = [.right(1), .left("x"), .right(2)]
/// let partition = PartitionedEithers(parsed)
/// partition.lefts   // ["x"]
/// partition.rights  // [1, 2]
/// ```
public struct PartitionedEithers<Left, Right> {
    /// The left values, in the order the sequence held them.
    public var lefts: [Left]
    /// The right values, in the order the sequence held them.
    public var rights: [Right]

    /// The lefts and rights of `eithers`, each in input order.
    ///
    /// - Parameter eithers: The values to split.
    /// - Complexity: O(*n*), where *n* is the length of `eithers`.
    public init<Eithers: Sequence>(_ eithers: Eithers) where Eithers.Element == Either<Left, Right> {
        var lefts: [Left] = []
        var rights: [Right] = []
        for either in eithers {
            switch either {
            case .left(let value): lefts.append(value)
            case .right(let value): rights.append(value)
            }
        }
        self.lefts = lefts
        self.rights = rights
    }
}

extension PartitionedEithers: Equatable where Left: Equatable, Right: Equatable {}
extension PartitionedEithers: Hashable where Left: Hashable, Right: Hashable {}
extension PartitionedEithers: Sendable where Left: Sendable, Right: Sendable {}
