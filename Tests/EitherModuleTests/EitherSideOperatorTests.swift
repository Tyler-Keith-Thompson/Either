// Each test is self-contained: it builds its own values and states its own expectations, so it
// can be copied into another file and still run. Nothing here is shared but the imports.

import EitherModule
import Testing

@Suite("Either: operators with a bare side value")
struct EitherSideOperatorTests {
    @Test("A left equals its bare value, in either order")
    func leftEqualsBareLeft() {
        let sut = Either<Int, String>.left(1)
        let value: Int = 1
        let other: Int = 2

        #expect(sut == value)
        #expect(value == sut)
        #expect(sut != other)
        #expect(other != sut)
    }

    @Test("A right equals its bare value, in either order")
    func rightEqualsBareRight() {
        let sut = Either<Int, String>.right("a")
        let value: String = "a"
        let other: String = "b"

        #expect(sut == value)
        #expect(value == sut)
        #expect(sut != other)
        #expect(other != sut)
    }

    @Test("A left never equals a bare right value, nor a right a bare left value")
    func sidesDiffer() {
        let left = Either<Int, String>.left(1)
        let right = Either<Int, String>.right("1")
        let leftValue: Int = 1
        let rightValue: String = "1"

        #expect(left != rightValue)
        #expect(!(left == rightValue))
        #expect(right != leftValue)
        #expect(!(right == leftValue))
    }

    @Test("With one type on both sides, a bare value is a left")
    func bareValueIsLeftWhenTypesMatch() {
        let left = Either<Int, Int>.left(1)
        let right = Either<Int, Int>.right(1)
        let value: Int = 1

        #expect(left == value)
        #expect(!(right == value))
        #expect(right != value)
        #expect(value == left)
        #expect(!(value == right))
    }

    @Test("A bare left sorts before any right and among lefts by value")
    func orderingWithBareLeft() {
        let smallLeft = Either<Int, String>.left(1)
        let anyRight = Either<Int, String>.right("a")
        let value: Int = 2

        #expect(smallLeft < value)
        #expect(smallLeft <= value)
        #expect(value > smallLeft)
        #expect(value >= smallLeft)
        #expect(anyRight > value)
        #expect(anyRight >= value)
        #expect(value < anyRight)
        #expect(value <= anyRight)
    }

    @Test("A bare right sorts after any left and among rights by value")
    func orderingWithBareRight() {
        let anyLeft = Either<Int, String>.left(99)
        let laterRight = Either<Int, String>.right("b")
        let value: String = "a"

        #expect(anyLeft < value)
        #expect(anyLeft <= value)
        #expect(value > anyLeft)
        #expect(value >= anyLeft)
        #expect(laterRight > value)
        #expect(laterRight >= value)
        #expect(value < laterRight)
        #expect(value <= laterRight)
    }

    @Test("Equal values compare as neither less nor greater, and as both <= and >=")
    func orderingWithEqualValue() {
        let left = Either<Int, String>.left(3)
        let right = Either<Int, String>.right("c")
        let leftValue: Int = 3
        let rightValue: String = "c"

        #expect(!(left < leftValue) && !(left > leftValue))
        #expect(left <= leftValue && left >= leftValue)
        #expect(!(right < rightValue) && !(right > rightValue))
        #expect(right <= rightValue && right >= rightValue)
    }

    @Test("With one type on both sides, a bare value in a comparison is a left")
    func orderingBareValueIsLeftWhenTypesMatch() {
        let right = Either<Int, Int>.right(0)
        let value: Int = 5

        #expect(right > value)
        #expect(value < right)
    }
}
