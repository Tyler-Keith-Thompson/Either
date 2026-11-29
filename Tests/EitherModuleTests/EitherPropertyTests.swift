// Property tests against a naive reference: a pair of optionals of which exactly one is set.
// Each test is self-contained; see EitherTests.swift.

import EitherModule
import EitherTestSupport
import PropertyBased
import Testing

@Suite("Either: properties")
struct EitherPropertyTests {
    @Test("A left reads back its value and no right", .tags(.randomized))
    func leftRoundTrip() async {
        await propertyCheck(count: 500, input: Gen.int()) { value in
            let actual = Either<Int, String>(value)

            #expect(actual.leftValue == value)
            #expect(actual.rightValue == nil)
        }
    }

    @Test("A right reads back its value and no left", .tags(.randomized))
    func rightRoundTrip() async {
        let text = Gen.letter.array(of: 0 ... 12).map { String($0) }
        await propertyCheck(count: 500, input: text) { value in
            let actual = Either<Int, String>(value)

            #expect(actual.leftValue == nil)
            #expect(actual.rightValue == value)
        }
    }

    @Test("Exactly one side is set, whichever case is built", .tags(.randomized))
    func exactlyOneSide() async {
        await propertyCheck(count: 500, input: Gen.int(), Gen.bool()) { value, isLeft in
            let expectedLeft: Int? = isLeft ? value : nil
            let expectedRight: Int? = isLeft ? nil : value

            let actual: Either<Int, Int> = isLeft ? .left(value) : .right(value)

            #expect(actual.leftValue == expectedLeft)
            #expect(actual.rightValue == expectedRight)
        }
    }

    @Test("either(ifLeft:ifRight:) applies the closure of the side that leftValue or rightValue holds", .tags(.randomized))
    func foldMatchesAccessors() async {
        await propertyCheck(count: 500, input: Gen.int(), Gen.bool()) { value, isLeft in
            let either: Either<Int, Int> = isLeft ? .left(value) : .right(value)
            let expected: String = either.leftValue.map { "left \($0)" } ?? either.rightValue.map { "right \($0)" } ?? ""

            let actual = either.either(ifLeft: { "left \($0)" }, ifRight: { "right \($0)" })

            #expect(actual == expected)
        }
    }
}
