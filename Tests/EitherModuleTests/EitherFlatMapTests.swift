// Each test is self-contained: it builds its own values and states its own expectations, so it
// can be copied into another file and still run. Nothing here is shared but the imports.

import EitherModule
import Testing

@Suite("Either.flatMapLeft and flatMapRight: hand-worked cases")
struct EitherFlatMapTests {
    struct Refused: Error, Equatable {}

    @Test("flatMapLeft on a left returns the transform's left")
    func flatMapLeftKeepsSide() {
        let either = Either<Int, String>(3)
        let expected: Int = 6

        let actual: Either<Int, String> = either.flatMapLeft { .left($0 * 2) }

        #expect(actual.leftValue == expected)
        #expect(actual.rightValue == nil)
    }

    @Test("flatMapLeft can turn a left into a right")
    func flatMapLeftSwitchesSide() {
        let either = Either<Int, String>(-1)
        let expected: String = "negative"

        let actual: Either<Int, String> = either.flatMapLeft { $0 < 0 ? .right("negative") : .left($0) }

        #expect(actual.leftValue == nil)
        #expect(actual.rightValue == expected)
    }

    @Test("flatMapLeft returns a right unchanged and never calls its closure")
    func flatMapLeftSkipsRight() {
        let either = Either<Int, String>("three")
        var calls: Int = 0
        func transform(_ value: Int) -> Either<Int, String> {
            calls += 1
            return .left(value)
        }
        let expected: String = "three"

        let actual = either.flatMapLeft(transform)

        #expect(actual.rightValue == expected)
        #expect(actual.leftValue == nil)
        #expect(calls == 0)
    }

    @Test("flatMapRight on a right returns the transform's right")
    func flatMapRightKeepsSide() {
        let either = Either<Int, String>("three")
        let expected: Int = 5

        let actual: Either<Int, Int> = either.flatMapRight { .right($0.count) }

        #expect(actual.leftValue == nil)
        #expect(actual.rightValue == expected)
    }

    @Test("flatMapRight can turn a right into a left")
    func flatMapRightSwitchesSide() {
        let either = Either<Int, String>("")
        let expected: Int = 0

        let actual: Either<Int, String> = either.flatMapRight { $0.isEmpty ? .left(0) : .right($0) }

        #expect(actual.leftValue == expected)
        #expect(actual.rightValue == nil)
    }

    @Test("flatMapRight returns a left unchanged and never calls its closure")
    func flatMapRightSkipsLeft() {
        let either = Either<Int, String>(3)
        var calls: Int = 0
        func transform(_ value: String) -> Either<Int, String> {
            calls += 1
            return .right(value)
        }
        let expected: Int = 3

        let actual = either.flatMapRight(transform)

        #expect(actual.leftValue == expected)
        #expect(actual.rightValue == nil)
        #expect(calls == 0)
    }

    @Test("flatMapLeft calls its closure once on a left")
    func flatMapLeftCallsOnce() {
        let either = Either<Int, String>(3)
        var calls: Int = 0
        func transform(_ value: Int) -> Either<Int, String> {
            calls += 1
            return .left(value)
        }
        let expected: Int = 1

        _ = either.flatMapLeft(transform)

        #expect(calls == expected)
    }

    @Test("flatMapRight calls its closure once on a right")
    func flatMapRightCallsOnce() {
        let either = Either<Int, String>("three")
        var calls: Int = 0
        func transform(_ value: String) -> Either<Int, String> {
            calls += 1
            return .right(value)
        }
        let expected: Int = 1

        _ = either.flatMapRight(transform)

        #expect(calls == expected)
    }

    @Test("An error flatMapLeft's transform throws reaches the caller")
    func flatMapLeftRethrows() {
        let either = Either<Int, String>(3)
        func refuse(_ value: Int) throws(Refused) -> Either<Int, String> { throw Refused() }
        let expected = Refused()

        #expect(throws: expected) { try either.flatMapLeft(refuse) }
    }

    @Test("An error flatMapRight's transform throws reaches the caller")
    func flatMapRightRethrows() {
        let either = Either<Int, String>("three")
        func refuse(_ value: String) throws(Refused) -> Either<Int, String> { throw Refused() }
        let expected = Refused()

        #expect(throws: expected) { try either.flatMapRight(refuse) }
    }
}
