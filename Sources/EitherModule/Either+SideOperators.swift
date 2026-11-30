// The operators that compare an Either with a bare side value. When `Left` and `Right` are one
// type, a bare value is a left. The left-side operators are static members of Either and the
// right-side ones global generic functions: Swift ranks a member above a global function with
// generic parameters of its own, so the left one wins where both apply. Rejected:
// `@_disfavoredOverload` on the right-side members, which a generic call site (such as
// `#expect(either == value)`) passes over for an `AnyHashable` comparison that is always false.
// Bodies name the case's type (`Self.left`), so `.left(rhs)` can't resolve to a nested Either.

extension Either where Left: Equatable {
    /// Whether `lhs` is a left holding `rhs`.
    ///
    /// ```swift
    /// Either<Int, String>.left(1) == 1  // true
    /// ```
    public static func == (lhs: Self, rhs: Left) -> Bool {
        lhs.leftValue == rhs
    }

    /// Whether `rhs` is a left holding `lhs`.
    public static func == (lhs: Left, rhs: Self) -> Bool {
        rhs.leftValue == lhs
    }

    /// Whether `lhs` is anything but a left holding `rhs`.
    public static func != (lhs: Self, rhs: Left) -> Bool {
        lhs.leftValue != rhs
    }

    /// Whether `rhs` is anything but a left holding `lhs`.
    public static func != (lhs: Left, rhs: Self) -> Bool {
        rhs.leftValue != lhs
    }
}

extension Either where Left: Comparable, Right: Comparable {
    /// Whether `lhs` sorts before the left `rhs`, in the order of ``Either``'s `Comparable`
    /// conformance: every left before every right.
    public static func < (lhs: Self, rhs: Left) -> Bool { lhs < Self.left(rhs) }

    /// Whether the left `lhs` sorts before `rhs`.
    public static func < (lhs: Left, rhs: Self) -> Bool { Self.left(lhs) < rhs }

    /// Whether `lhs` sorts before or equals the left `rhs`.
    public static func <= (lhs: Self, rhs: Left) -> Bool { lhs <= Self.left(rhs) }

    /// Whether the left `lhs` sorts before or equals `rhs`.
    public static func <= (lhs: Left, rhs: Self) -> Bool { Self.left(lhs) <= rhs }

    /// Whether `lhs` sorts after the left `rhs`.
    public static func > (lhs: Self, rhs: Left) -> Bool { lhs > Self.left(rhs) }

    /// Whether the left `lhs` sorts after `rhs`.
    public static func > (lhs: Left, rhs: Self) -> Bool { Self.left(lhs) > rhs }

    /// Whether `lhs` sorts after or equals the left `rhs`.
    public static func >= (lhs: Self, rhs: Left) -> Bool { lhs >= Self.left(rhs) }

    /// Whether the left `lhs` sorts after or equals `rhs`.
    public static func >= (lhs: Left, rhs: Self) -> Bool { Self.left(lhs) >= rhs }
}

/// Whether `lhs` is a right holding `rhs`.
///
/// When `Left` and `Right` are one type, `==` reads the bare value as a left instead.
public func == <Left, Right: Equatable>(lhs: Either<Left, Right>, rhs: Right) -> Bool {
    lhs.rightValue == rhs
}

/// Whether `rhs` is a right holding `lhs`.
public func == <Left, Right: Equatable>(lhs: Right, rhs: Either<Left, Right>) -> Bool {
    rhs.rightValue == lhs
}

/// Whether `lhs` is anything but a right holding `rhs`.
public func != <Left, Right: Equatable>(lhs: Either<Left, Right>, rhs: Right) -> Bool {
    lhs.rightValue != rhs
}

/// Whether `rhs` is anything but a right holding `lhs`.
public func != <Left, Right: Equatable>(lhs: Right, rhs: Either<Left, Right>) -> Bool {
    rhs.rightValue != lhs
}

/// Whether `lhs` sorts before the right `rhs`: any left does, and a right whose value is less.
public func < <Left: Comparable, Right: Comparable>(lhs: Either<Left, Right>, rhs: Right) -> Bool {
    lhs < Either<Left, Right>.right(rhs)
}

/// Whether the right `lhs` sorts before `rhs`.
public func < <Left: Comparable, Right: Comparable>(lhs: Right, rhs: Either<Left, Right>) -> Bool {
    Either<Left, Right>.right(lhs) < rhs
}

/// Whether `lhs` sorts before or equals the right `rhs`.
public func <= <Left: Comparable, Right: Comparable>(lhs: Either<Left, Right>, rhs: Right) -> Bool {
    lhs <= Either<Left, Right>.right(rhs)
}

/// Whether the right `lhs` sorts before or equals `rhs`.
public func <= <Left: Comparable, Right: Comparable>(lhs: Right, rhs: Either<Left, Right>) -> Bool {
    Either<Left, Right>.right(lhs) <= rhs
}

/// Whether `lhs` sorts after the right `rhs`.
public func > <Left: Comparable, Right: Comparable>(lhs: Either<Left, Right>, rhs: Right) -> Bool {
    lhs > Either<Left, Right>.right(rhs)
}

/// Whether the right `lhs` sorts after `rhs`.
public func > <Left: Comparable, Right: Comparable>(lhs: Right, rhs: Either<Left, Right>) -> Bool {
    Either<Left, Right>.right(lhs) > rhs
}

/// Whether `lhs` sorts after or equals the right `rhs`.
public func >= <Left: Comparable, Right: Comparable>(lhs: Either<Left, Right>, rhs: Right) -> Bool {
    lhs >= Either<Left, Right>.right(rhs)
}

/// Whether the right `lhs` sorts after or equals `rhs`.
public func >= <Left: Comparable, Right: Comparable>(lhs: Right, rhs: Either<Left, Right>) -> Bool {
    Either<Left, Right>.right(lhs) >= rhs
}
