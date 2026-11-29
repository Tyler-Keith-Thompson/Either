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

    @Test("Mapping with the identity function changes nothing", .tags(.randomized))
    func identityLaw() async {
        let text = Gen.letter.array(of: 0 ... 12).map { String($0) }
        await propertyCheck(count: 500, input: Gen.int(), text, Gen.bool()) { number, word, isLeft in
            let either: Either<Int, String> = isLeft ? .left(number) : .right(word)

            let bimapped = either.bimap(ifLeft: { $0 }, ifRight: { $0 })
            let leftMapped = either.mapLeft { $0 }
            let rightMapped = either.mapRight { $0 }

            for actual in [bimapped, leftMapped, rightMapped] {
                #expect(actual.leftValue == either.leftValue)
                #expect(actual.rightValue == either.rightValue)
            }
        }
    }

    @Test("Mapping twice equals mapping once with the composition", .tags(.randomized))
    func compositionLaw() async {
        let text = Gen.letter.array(of: 0 ... 12).map { String($0) }
        await propertyCheck(count: 500, input: Gen.int(in: -1_000 ... 1_000), text, Gen.bool()) { number, word, isLeft in
            let either: Either<Int, String> = isLeft ? .left(number) : .right(word)
            func double(_ value: Int) -> Int { value * 2 }
            func describe(_ value: Int) -> String { "#\(value)" }
            func count(_ value: String) -> Int { value.count }
            func negate(_ value: Int) -> Int { -value }

            let bimappedTwice = either.bimap(ifLeft: double, ifRight: count).bimap(ifLeft: describe, ifRight: negate)
            let bimappedOnce = either.bimap(ifLeft: { describe(double($0)) }, ifRight: { negate(count($0)) })
            let leftTwice = either.mapLeft(double).mapLeft(describe)
            let leftOnce = either.mapLeft { describe(double($0)) }
            let rightTwice = either.mapRight(count).mapRight(negate)
            let rightOnce = either.mapRight { negate(count($0)) }

            #expect(bimappedTwice.leftValue == bimappedOnce.leftValue)
            #expect(bimappedTwice.rightValue == bimappedOnce.rightValue)
            #expect(leftTwice.leftValue == leftOnce.leftValue)
            #expect(leftTwice.rightValue == leftOnce.rightValue)
            #expect(rightTwice.leftValue == rightOnce.leftValue)
            #expect(rightTwice.rightValue == rightOnce.rightValue)
        }
    }
}
