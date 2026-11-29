// Each test is self-contained: it builds its own values and states its own expectations, so it
// can be copied into another file and still run. Nothing here is shared but the imports.

import EitherModule
import Testing

@Suite("Either: hand-worked cases")
struct EitherTests {
    @Test("A value of the left type makes a left")
    func leftInitializer() {
        let expected: Int = 1

        let actual = Either<Int, String>(expected)

        #expect(actual.leftValue == expected)
        #expect(actual.rightValue == nil)
    }

    @Test("A value of the right type makes a right")
    func rightInitializer() {
        let expected: String = "one"

        let actual = Either<Int, String>(expected)

        #expect(actual.leftValue == nil)
        #expect(actual.rightValue == expected)
    }

    @Test("The left case reads back through leftValue alone")
    func leftCase() {
        let expected: Int = 7

        let actual = Either<Int, String>.left(expected)

        #expect(actual.leftValue == expected)
        #expect(actual.rightValue == nil)
    }

    @Test("The right case reads back through rightValue alone")
    func rightCase() {
        let expected: String = "seven"

        let actual = Either<Int, String>.right(expected)

        #expect(actual.leftValue == nil)
        #expect(actual.rightValue == expected)
    }

    @Test("With one type on both sides, the case alone decides the side")
    func sameTypeOnBothSides() {
        let expected: Int = 2

        let left = Either<Int, Int>.left(expected)
        let right = Either<Int, Int>.right(expected)

        #expect(left.leftValue == expected)
        #expect(left.rightValue == nil)
        #expect(right.leftValue == nil)
        #expect(right.rightValue == expected)
    }

    @Test("A nil payload is a present side, apart from the absent one")
    func optionalPayload() {
        let payload: Int? = nil
        let expected: Int?? = .some(nil)

        let actual = Either<Int?, String>.left(payload)

        #expect(actual.leftValue == expected)
        #expect(actual.rightValue == nil)
    }

    @Test("An empty value is still a value of its side")
    func emptyValue() {
        let expected: String = ""

        let actual = Either<Int, String>(expected)

        #expect(actual.leftValue == nil)
        #expect(actual.rightValue == expected)
    }

    @Test("An Either of Sendable sides crosses a task boundary")
    func crossesTaskBoundary() async {
        let expected: Int = 3
        let either = Either<Int, String>(expected)

        let actual = await Task.detached { either.leftValue }.value

        #expect(actual == expected)
    }
}
