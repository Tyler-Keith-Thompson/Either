// Each test is self-contained: it builds its own values and states its own expectations, so it
// can be copied into another file and still run. Nothing here is shared but the imports.

import EitherModule
import EitherTestSupport
import Testing

@Suite("Either: Equatable and Hashable", .tags(.conformance))
struct EitherHashableTests {
    @Test("Two lefts of equal values are equal")
    func equalLefts() {
        let first = Either<Int, String>.left(1)
        let second = Either<Int, String>.left(1)

        #expect(first == second)
    }

    @Test("Two rights of equal values are equal")
    func equalRights() {
        let first = Either<Int, String>.right("one")
        let second = Either<Int, String>.right("one")

        #expect(first == second)
    }

    @Test("Lefts of different values differ")
    func differentLefts() {
        let first = Either<Int, String>.left(1)
        let second = Either<Int, String>.left(2)

        #expect(first != second)
    }

    @Test("A left and a right holding equal values are not equal")
    func sidesDiffer() {
        let left = Either<Int, Int>.left(1)
        let right = Either<Int, Int>.right(1)

        #expect(left != right)
        #expect(right != left)
    }

    @Test("A left and a right holding equal values are two members of a set")
    func sidesHashApart() {
        let expected: Int = 2

        let actual = Set([Either<Int, Int>.left(1), .right(1)]).count

        #expect(actual == expected)
    }

    @Test("Equal values collapse to one member of a set")
    func equalValuesCollapse() {
        let expected: Int = 2

        let actual = Set([Either<Int, String>.left(1), .left(1), .right("one"), .right("one")]).count

        #expect(actual == expected)
    }

    @Test("An Either keys a dictionary by side and value")
    func dictionaryKey() {
        let counts: [Either<Int, Int>: String] = [.left(1): "left one", .right(1): "right one"]
        let expected: String = "right one"

        let actual = counts[.right(1)]

        #expect(actual == expected)
    }
}
