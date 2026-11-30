// Property tests against a naive reference: a pair of optionals of which exactly one is set.
// Each test is self-contained; see EitherTests.swift.

import EitherModule
import EitherTestSupport
import Foundation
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

    @Test("flatMapRight: a right of a value, flat-mapped, is the transform of the value", .tags(.randomized))
    func flatMapRightLeftIdentity() async {
        await propertyCheck(count: 500, input: Gen.int(in: -1_000 ... 1_000)) { value in
            func transform(_ value: Int) -> Either<String, Int> { value < 0 ? .left("#\(value)") : .right(value * 2) }
            let expected = transform(value)

            let actual = Either<String, Int>.right(value).flatMapRight(transform)

            #expect(actual.leftValue == expected.leftValue)
            #expect(actual.rightValue == expected.rightValue)
        }
    }

    @Test("flatMapRight: flat-mapping into a right changes nothing", .tags(.randomized))
    func flatMapRightRightIdentity() async {
        let text = Gen.letter.array(of: 0 ... 12).map { String($0) }
        await propertyCheck(count: 500, input: Gen.int(), text, Gen.bool()) { number, word, isLeft in
            let either: Either<String, Int> = isLeft ? .left(word) : .right(number)

            let actual = either.flatMapRight { Either<String, Int>.right($0) }

            #expect(actual.leftValue == either.leftValue)
            #expect(actual.rightValue == either.rightValue)
        }
    }

    @Test("flatMapRight: nesting the second transform inside the first changes nothing", .tags(.randomized))
    func flatMapRightAssociativity() async {
        let text = Gen.letter.array(of: 0 ... 12).map { String($0) }
        await propertyCheck(count: 500, input: Gen.int(in: -1_000 ... 1_000), text, Gen.bool()) { number, word, isLeft in
            let either: Either<String, Int> = isLeft ? .left(word) : .right(number)
            func halve(_ value: Int) -> Either<String, Int> { value % 2 == 0 ? .right(value / 2) : .left("odd \(value)") }
            func describe(_ value: Int) -> Either<String, String> { value < 0 ? .left("negative") : .right("#\(value)") }

            let chained = either.flatMapRight(halve).flatMapRight(describe)
            let nested = either.flatMapRight { halve($0).flatMapRight(describe) }

            #expect(chained.leftValue == nested.leftValue)
            #expect(chained.rightValue == nested.rightValue)
        }
    }

    @Test("flatMapLeft: a left of a value, flat-mapped, is the transform of the value", .tags(.randomized))
    func flatMapLeftLeftIdentity() async {
        await propertyCheck(count: 500, input: Gen.int(in: -1_000 ... 1_000)) { value in
            func transform(_ value: Int) -> Either<Int, String> { value < 0 ? .right("#\(value)") : .left(value * 2) }
            let expected = transform(value)

            let actual = Either<Int, String>.left(value).flatMapLeft(transform)

            #expect(actual.leftValue == expected.leftValue)
            #expect(actual.rightValue == expected.rightValue)
        }
    }

    @Test("flatMapLeft: flat-mapping into a left changes nothing", .tags(.randomized))
    func flatMapLeftRightIdentity() async {
        let text = Gen.letter.array(of: 0 ... 12).map { String($0) }
        await propertyCheck(count: 500, input: Gen.int(), text, Gen.bool()) { number, word, isLeft in
            let either: Either<Int, String> = isLeft ? .left(number) : .right(word)

            let actual = either.flatMapLeft { Either<Int, String>.left($0) }

            #expect(actual.leftValue == either.leftValue)
            #expect(actual.rightValue == either.rightValue)
        }
    }

    @Test("flatMapLeft: nesting the second transform inside the first changes nothing", .tags(.randomized))
    func flatMapLeftAssociativity() async {
        let text = Gen.letter.array(of: 0 ... 12).map { String($0) }
        await propertyCheck(count: 500, input: Gen.int(in: -1_000 ... 1_000), text, Gen.bool()) { number, word, isLeft in
            let either: Either<Int, String> = isLeft ? .left(number) : .right(word)
            func halve(_ value: Int) -> Either<Int, String> { value % 2 == 0 ? .left(value / 2) : .right("odd \(value)") }
            func describe(_ value: Int) -> Either<String, String> { value < 0 ? .right("negative") : .left("#\(value)") }

            let chained = either.flatMapLeft(halve).flatMapLeft(describe)
            let nested = either.flatMapLeft { halve($0).flatMapLeft(describe) }

            #expect(chained.leftValue == nested.leftValue)
            #expect(chained.rightValue == nested.rightValue)
        }
    }

    @Test("== agrees with comparing the side and then the value", .tags(.randomized, .conformance))
    func equalityMatchesReference() async {
        let value = Gen.int(in: -3 ... 3)
        await propertyCheck(count: 500, input: value, Gen.bool(), value, Gen.bool()) { first, firstIsLeft, second, secondIsLeft in
            let lhs: Either<Int, Int> = firstIsLeft ? .left(first) : .right(first)
            let rhs: Either<Int, Int> = secondIsLeft ? .left(second) : .right(second)
            let expected: Bool = firstIsLeft == secondIsLeft && first == second

            let actual = lhs == rhs

            #expect(actual == expected)
            #expect((rhs == lhs) == expected)
            #expect(lhs == lhs)
        }
    }

    @Test("Equal values have equal hashes", .tags(.randomized, .conformance))
    func equalValuesHashEqually() async {
        let text = Gen.letter.array(of: 0 ... 3).map { String($0) }
        await propertyCheck(count: 500, input: Gen.int(in: -3 ... 3), text, Gen.bool()) { number, word, isLeft in
            let first: Either<Int, String> = isLeft ? .left(number) : .right(word)
            let second: Either<Int, String> = isLeft ? .left(number) : .right(word)

            #expect(first == second)
            #expect(first.hashValue == second.hashValue)
        }
    }

    @Test("< agrees with comparing the side, left first, and then the value", .tags(.randomized, .conformance))
    func orderMatchesReference() async {
        let value = Gen.int(in: -3 ... 3)
        await propertyCheck(count: 500, input: value, Gen.bool(), value, Gen.bool()) { first, firstIsLeft, second, secondIsLeft in
            let lhs: Either<Int, Int> = firstIsLeft ? .left(first) : .right(first)
            let rhs: Either<Int, Int> = secondIsLeft ? .left(second) : .right(second)
            let expected: Bool = firstIsLeft == secondIsLeft ? first < second : firstIsLeft

            let actual = lhs < rhs

            #expect(actual == expected)
        }
    }

    @Test("< is irreflexive, asymmetric and transitive", .tags(.randomized, .conformance))
    func strictTotalOrder() async {
        let value = Gen.int(in: -2 ... 2)
        let side = Gen.bool()
        await propertyCheck(count: 500, input: value, side, value, side, value, side) { one, oneIsLeft, two, twoIsLeft, three, threeIsLeft in
            let lower: Either<Int, Int> = oneIsLeft ? .left(one) : .right(one)
            let middle: Either<Int, Int> = twoIsLeft ? .left(two) : .right(two)
            let upper: Either<Int, Int> = threeIsLeft ? .left(three) : .right(three)

            #expect(!(lower < lower))
            #expect(!(lower < middle && middle < lower))
            #expect(!(lower < middle && middle < upper) || lower < upper)
            #expect(lower < middle || middle < lower || lower == middle)
        }
    }

    @Test("Encoding to JSON and decoding back gives the same Either", .tags(.randomized, .conformance))
    func codableRoundTrip() async {
        let text = Gen.letter.array(of: 0 ... 12).map { String($0) }
        await propertyCheck(count: 300, input: Gen.int(), text, Gen.bool()) { number, word, isLeft in
            let expected: Either<Int, String> = isLeft ? .left(number) : .right(word)

            let actual = try JSONDecoder().decode(Either<Int, String>.self, from: JSONEncoder().encode(expected))

            #expect(actual == expected)
        }
    }

    @Test("swapped twice is the identity, and swapped once trades the sides", .tags(.randomized))
    func swappedLaws() async {
        let text = Gen.letter.array(of: 0 ... 12).map { String($0) }
        await propertyCheck(count: 500, input: Gen.int(), text, Gen.bool()) { number, word, isLeft in
            let either: Either<Int, String> = isLeft ? .left(number) : .right(word)

            let once = either.swapped
            let twice = once.swapped

            #expect(twice == either)
            #expect(once.leftValue == either.rightValue)
            #expect(once.rightValue == either.leftValue)
            #expect(either.isLeft == (either.leftValue != nil))
            #expect(either.isRight == (either.rightValue != nil))
        }
    }

    @Test("Converting to Result and back is the identity, both ways round", .tags(.randomized))
    func resultRoundTrip() async {
        struct Failure: Error, Equatable {
            let code: Int
        }
        await propertyCheck(count: 500, input: Gen.int(), Gen.int(), Gen.bool()) { value, code, isFailure in
            let either: Either<Failure, Int> = isFailure ? .left(Failure(code: code)) : .right(value)
            let result: Result<Int, Failure> = isFailure ? .failure(Failure(code: code)) : .success(value)

            #expect(Either(result: Result(either)) == either)
            #expect(Result(Either(result: result)) == result)
        }
    }

    @Test("A partition holds exactly the lefts and the rights a filter finds, in order", .tags(.randomized))
    func partitionMatchesReference() async {
        let element = Gen.int(in: -50 ... 50).map { $0 < 0 ? Either<Int, Int>.left($0) : .right($0) }
        await propertyCheck(count: 300, input: element.array(of: 0 ... 20)) { eithers in
            let expectedLefts: [Int] = eithers.compactMap(\.leftValue)
            let expectedRights: [Int] = eithers.compactMap(\.rightValue)

            let actual = PartitionedEithers(eithers)

            #expect(actual.lefts == expectedLefts)
            #expect(actual.rights == expectedRights)
        }
    }
}
