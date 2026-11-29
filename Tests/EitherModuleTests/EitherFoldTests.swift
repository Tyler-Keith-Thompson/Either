// Each test is self-contained: it builds its own values and states its own expectations, so it
// can be copied into another file and still run. Nothing here is shared but the imports.

import EitherModule
import Testing

@Suite("Either.either(ifLeft:ifRight:): hand-worked cases")
struct EitherFoldTests {
    struct Refused: Error, Equatable {
        let side: String
    }

    @Test("A left runs ifLeft on its value")
    func foldsLeft() {
        let either = Either<Int, String>(4)
        let expected: String = "left 4"

        let actual = either.either(ifLeft: { "left \($0)" }, ifRight: { "right \($0)" })

        #expect(actual == expected)
    }

    @Test("A right runs ifRight on its value")
    func foldsRight() {
        let either = Either<Int, String>("four")
        let expected: String = "right four"

        let actual = either.either(ifLeft: { "left \($0)" }, ifRight: { "right \($0)" })

        #expect(actual == expected)
    }

    @Test("With one type on both sides, the case alone picks the closure")
    func sameTypeOnBothSides() {
        let left = Either<Int, Int>.left(5)
        let right = Either<Int, Int>.right(5)
        let expectedLeft: Int = -5
        let expectedRight: Int = 50

        let actualLeft = left.either(ifLeft: { -$0 }, ifRight: { $0 * 10 })
        let actualRight = right.either(ifLeft: { -$0 }, ifRight: { $0 * 10 })

        #expect(actualLeft == expectedLeft)
        #expect(actualRight == expectedRight)
    }

    @Test("A left never calls ifRight")
    func leftSkipsIfRight() {
        let either = Either<Int, String>(1)
        var calls: [String] = []
        func ifLeft(_ value: Int) -> Int {
            calls.append("left")
            return value
        }
        func ifRight(_ value: String) -> Int {
            calls.append("right")
            return value.count
        }
        let expected: [String] = ["left"]

        _ = either.either(ifLeft: ifLeft, ifRight: ifRight)

        #expect(calls == expected)
    }

    @Test("A right never calls ifLeft")
    func rightSkipsIfLeft() {
        let either = Either<Int, String>("one")
        var calls: [String] = []
        func ifLeft(_ value: Int) -> Int {
            calls.append("left")
            return value
        }
        func ifRight(_ value: String) -> Int {
            calls.append("right")
            return value.count
        }
        let expected: [String] = ["right"]

        _ = either.either(ifLeft: ifLeft, ifRight: ifRight)

        #expect(calls == expected)
    }

    @Test("An error ifLeft throws on a left reaches the caller")
    func leftRethrows() {
        let either = Either<Int, String>(1)
        func ifLeft(_ value: Int) throws(Refused) -> Int { throw Refused(side: "left") }
        func ifRight(_ value: String) throws(Refused) -> Int { value.count }
        let expected = Refused(side: "left")

        #expect(throws: expected) {
            try either.either(ifLeft: ifLeft, ifRight: ifRight)
        }
    }

    @Test("An error ifRight throws on a right reaches the caller")
    func rightRethrows() {
        let either = Either<Int, String>("one")
        func ifLeft(_ value: Int) throws(Refused) -> Int { value }
        func ifRight(_ value: String) throws(Refused) -> Int { throw Refused(side: "right") }
        let expected = Refused(side: "right")

        #expect(throws: expected) {
            try either.either(ifLeft: ifLeft, ifRight: ifRight)
        }
    }

    @Test("A closure that would throw on the absent side throws nothing")
    func absentSideDoesNotThrow() throws {
        let either = Either<Int, String>(2)
        func ifLeft(_ value: Int) throws(Refused) -> Int { value * 2 }
        func ifRight(_ value: String) throws(Refused) -> Int { throw Refused(side: "right") }
        let expected: Int = 4

        let actual = try either.either(ifLeft: ifLeft, ifRight: ifRight)

        #expect(actual == expected)
    }
}
