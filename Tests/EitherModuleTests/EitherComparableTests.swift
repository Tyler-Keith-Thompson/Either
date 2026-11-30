// Each test is self-contained: it builds its own values and states its own expectations, so it
// can be copied into another file and still run. Nothing here is shared but the imports.

import EitherModule
import EitherTestSupport
import Testing

@Suite("Either: Comparable", .tags(.conformance))
struct EitherComparableTests {
    @Test("Every left sorts before every right, whatever the values")
    func leftBeforeRight() {
        let left = Either<Int, Int>.left(5)
        let right = Either<Int, Int>.right(0)

        #expect(left < right)
        #expect(!(right < left))
    }

    @Test("Two lefts compare as their values do")
    func leftsCompareByValue() {
        let smaller = Either<Int, String>.left(1)
        let larger = Either<Int, String>.left(2)

        #expect(smaller < larger)
        #expect(!(larger < smaller))
    }

    @Test("Two rights compare as their values do")
    func rightsCompareByValue() {
        let smaller = Either<Int, String>.right("a")
        let larger = Either<Int, String>.right("b")

        #expect(smaller < larger)
        #expect(!(larger < smaller))
    }

    @Test("Sorting puts the lefts first, each side in its own order")
    func sorting() {
        let values: [Either<Int, String>] = [.right("b"), .left(3), .right("a"), .left(-1)]
        let expected: [Either<Int, String>] = [.left(-1), .left(3), .right("a"), .right("b")]

        let actual = values.sorted()

        #expect(actual == expected)
    }
}
