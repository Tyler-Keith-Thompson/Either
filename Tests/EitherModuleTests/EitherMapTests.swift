// Each test is self-contained: it builds its own values and states its own expectations, so it
// can be copied into another file and still run. Nothing here is shared but the imports.

import EitherModule
import Testing

@Suite("Either.bimap, mapLeft and mapRight: hand-worked cases")
struct EitherMapTests {
    struct Refused: Error, Equatable {}

    @Test("bimap transforms a left with ifLeft")
    func bimapLeft() {
        let either = Either<Int, String>(3)
        let expected: Double = 1.5

        let actual = either.bimap(ifLeft: { Double($0) / 2 }, ifRight: { $0.count })

        #expect(actual.leftValue == expected)
        #expect(actual.rightValue == nil)
    }

    @Test("bimap transforms a right with ifRight")
    func bimapRight() {
        let either = Either<Int, String>("three")
        let expected: Int = 5

        let actual = either.bimap(ifLeft: { Double($0) / 2 }, ifRight: { $0.count })

        #expect(actual.leftValue == nil)
        #expect(actual.rightValue == expected)
    }

    @Test("bimap keeps the side when both sides share a type")
    func bimapSameType() {
        let left = Either<Int, Int>.left(4)
        let right = Either<Int, Int>.right(4)
        let expectedLeft: Int = -4
        let expectedRight: Int = 40

        let actualLeft = left.bimap(ifLeft: { -$0 }, ifRight: { $0 * 10 })
        let actualRight = right.bimap(ifLeft: { -$0 }, ifRight: { $0 * 10 })

        #expect(actualLeft.leftValue == expectedLeft)
        #expect(actualLeft.rightValue == nil)
        #expect(actualRight.leftValue == nil)
        #expect(actualRight.rightValue == expectedRight)
    }

    @Test("mapLeft transforms a left")
    func mapLeftOnLeft() {
        let either = Either<Int, String>(3)
        let expected: String = "3!"

        let actual = either.mapLeft { "\($0)!" }

        #expect(actual.leftValue == expected)
        #expect(actual.rightValue == nil)
    }

    @Test("mapLeft returns a right unchanged")
    func mapLeftOnRight() {
        let either = Either<Int, String>("three")
        let expected: String = "three"

        let actual = either.mapLeft { "\($0)!" }

        #expect(actual.leftValue == nil)
        #expect(actual.rightValue == expected)
    }

    @Test("mapRight transforms a right")
    func mapRightOnRight() {
        let either = Either<Int, String>("three")
        let expected: Int = 5

        let actual = either.mapRight { $0.count }

        #expect(actual.leftValue == nil)
        #expect(actual.rightValue == expected)
    }

    @Test("mapRight returns a left unchanged")
    func mapRightOnLeft() {
        let either = Either<Int, String>(3)
        let expected: Int = 3

        let actual = either.mapRight { $0.count }

        #expect(actual.leftValue == expected)
        #expect(actual.rightValue == nil)
    }

    @Test("mapLeft on a right never calls its closure")
    func mapLeftSkipsRight() {
        let either = Either<Int, String>("three")
        var calls: Int = 0
        func transform(_ value: Int) -> Int {
            calls += 1
            return value
        }
        let expected: Int = 0

        _ = either.mapLeft(transform)

        #expect(calls == expected)
    }

    @Test("mapRight on a left never calls its closure")
    func mapRightSkipsLeft() {
        let either = Either<Int, String>(3)
        var calls: Int = 0
        func transform(_ value: String) -> String {
            calls += 1
            return value
        }
        let expected: Int = 0

        _ = either.mapRight(transform)

        #expect(calls == expected)
    }

    @Test("bimap calls only the present side's closure, once")
    func bimapCallsOneClosure() {
        let either = Either<Int, String>(3)
        var calls: [String] = []
        func ifLeft(_ value: Int) -> Int {
            calls.append("left")
            return value
        }
        func ifRight(_ value: String) -> String {
            calls.append("right")
            return value
        }
        let expected: [String] = ["left"]

        _ = either.bimap(ifLeft: ifLeft, ifRight: ifRight)

        #expect(calls == expected)
    }

    @Test("bimap calls a right's closure once")
    func bimapCallsRightOnce() {
        let either = Either<Int, String>("three")
        var calls: [String] = []
        func ifLeft(_ value: Int) -> Int {
            calls.append("left")
            return value
        }
        func ifRight(_ value: String) -> String {
            calls.append("right")
            return value
        }
        let expected: [String] = ["right"]

        _ = either.bimap(ifLeft: ifLeft, ifRight: ifRight)

        #expect(calls == expected)
    }

    @Test("mapLeft calls its closure once on a left")
    func mapLeftCallsOnce() {
        let either = Either<Int, String>(3)
        var calls: Int = 0
        func transform(_ value: Int) -> Int {
            calls += 1
            return value
        }
        let expected: Int = 1

        _ = either.mapLeft(transform)

        #expect(calls == expected)
    }

    @Test("mapRight calls its closure once on a right")
    func mapRightCallsOnce() {
        let either = Either<Int, String>("three")
        var calls: Int = 0
        func transform(_ value: String) -> String {
            calls += 1
            return value
        }
        let expected: Int = 1

        _ = either.mapRight(transform)

        #expect(calls == expected)
    }

    @Test("An error the transform throws reaches the caller of each map")
    func errorsPropagate() {
        let left = Either<Int, String>(3)
        let right = Either<Int, String>("three")
        func refuseInt(_ value: Int) throws(Refused) -> Int { throw Refused() }
        func refuseString(_ value: String) throws(Refused) -> String { throw Refused() }
        let expected = Refused()

        #expect(throws: expected) { try left.mapLeft(refuseInt) }
        #expect(throws: expected) { try right.mapRight(refuseString) }
        #expect(throws: expected) { try left.bimap(ifLeft: refuseInt, ifRight: refuseString) }
        #expect(throws: expected) { try right.bimap(ifLeft: refuseInt, ifRight: refuseString) }
    }

    @Test("A throwing transform on the absent side throws nothing")
    func absentSideDoesNotThrow() throws {
        let either = Either<Int, String>("three")
        func refuseInt(_ value: Int) throws(Refused) -> Int { throw Refused() }
        let expected: String = "three"

        let actual = try either.mapLeft(refuseInt)

        #expect(actual.rightValue == expected)
    }
}
