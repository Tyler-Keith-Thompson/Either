// Each test is self-contained: it builds its own values and states its own expectations, so it
// can be copied into another file and still run. Nothing here is shared but the imports.

import EitherModule
import Testing

@Suite("Either: swapped, isLeft, isRight, Result and PartitionedEithers")
struct EitherConvenienceTests {
    struct Refused: Error, Equatable {}

    @Test("isLeft and isRight are true for their own case alone")
    func sidePredicates() {
        let left = Either<Int, String>.left(1)
        let right = Either<Int, String>.right("a")

        #expect(left.isLeft)
        #expect(!left.isRight)
        #expect(right.isRight)
        #expect(!right.isLeft)
    }

    @Test("With one type on both sides, the case alone decides isLeft and isRight")
    func sidePredicatesSameType() {
        let left = Either<Int, Int>.left(1)
        let right = Either<Int, Int>.right(1)

        #expect(left.isLeft && !left.isRight)
        #expect(right.isRight && !right.isLeft)
    }

    @Test("swapped turns a left into a right")
    func swapsLeft() {
        let sut = Either<Int, String>.left(3)
        let expected = Either<String, Int>.right(3)

        let actual = sut.swapped

        #expect(actual == expected)
    }

    @Test("swapped turns a right into a left")
    func swapsRight() {
        let sut = Either<Int, String>.right("three")
        let expected = Either<String, Int>.left("three")

        let actual = sut.swapped

        #expect(actual == expected)
    }

    @Test("A success becomes a right and a failure a left")
    func fromResult() {
        let success = Result<Int, Refused>.success(1)
        let failure = Result<Int, Refused>.failure(Refused())
        let expectedSuccess = Either<Refused, Int>.right(1)
        let expectedFailure = Either<Refused, Int>.left(Refused())

        let actualSuccess = Either(result: success)
        let actualFailure = Either(result: failure)

        #expect(actualSuccess == expectedSuccess)
        #expect(actualFailure == expectedFailure)
    }

    @Test("A right becomes a success and a left a failure")
    func toResult() {
        let right = Either<Refused, Int>.right(1)
        let left = Either<Refused, Int>.left(Refused())
        let expectedSuccess = Result<Int, Refused>.success(1)
        let expectedFailure = Result<Int, Refused>.failure(Refused())

        let actualSuccess = Result(right)
        let actualFailure = Result(left)

        #expect(actualSuccess == expectedSuccess)
        #expect(actualFailure == expectedFailure)
    }

    @Test("Partitioning keeps each side's values in input order")
    func partitionKeepsOrder() {
        let eithers: [Either<String, Int>] = [.right(1), .left("x"), .right(2), .left("y"), .right(3)]
        let expectedLefts: [String] = ["x", "y"]
        let expectedRights: [Int] = [1, 2, 3]

        let actual = PartitionedEithers(eithers)

        #expect(actual.lefts == expectedLefts)
        #expect(actual.rights == expectedRights)
    }

    @Test("Partitioning nothing gives no lefts and no rights")
    func partitionEmpty() {
        let eithers: [Either<String, Int>] = []

        let actual = PartitionedEithers(eithers)

        #expect(actual.lefts.isEmpty)
        #expect(actual.rights.isEmpty)
    }

    @Test("Partitioning one side alone leaves the other empty")
    func partitionOneSide() {
        let eithers: [Either<String, Int>] = [.left("a"), .left("b")]
        let expectedLefts: [String] = ["a", "b"]

        let actual = PartitionedEithers(eithers)

        #expect(actual.lefts == expectedLefts)
        #expect(actual.rights.isEmpty)
    }

    @Test("Partitioning reads any sequence, a lazy one included")
    func partitionLazySequence() {
        let eithers = (1 ... 4).lazy.map { $0.isMultiple(of: 2) ? Either<Int, Int>.right($0) : .left($0) }
        let expectedLefts: [Int] = [1, 3]
        let expectedRights: [Int] = [2, 4]

        let actual = PartitionedEithers(eithers)

        #expect(actual.lefts == expectedLefts)
        #expect(actual.rights == expectedRights)
    }
}
