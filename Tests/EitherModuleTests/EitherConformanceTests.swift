// Each test is self-contained: it builds its own values and states its own expectations, so it
// can be copied into another file and still run. Nothing here is shared but the imports.

import EitherModule
import EitherTestSupport
import Testing

@Suite("Either: CustomStringConvertible, Error and Identifiable", .tags(.conformance))
struct EitherConformanceTests {
    struct NotFound: Error, Equatable {}
    struct Corrupt: Error, Equatable {
        let offset: Int
    }

    struct User: Identifiable {
        let id: Int
    }
    struct Team: Identifiable {
        let id: Int
    }

    @Test("A right's description is its value's, with nothing for the side")
    func describesRight() {
        let expected: String = "a"

        let actual = String(describing: Either<Int, String>("a"))

        #expect(actual == expected)
    }

    @Test("A left's description is its value's, with nothing for the side")
    func describesLeft() {
        let expected: String = "42"

        let actual = String(describing: Either<Int, String>(42))

        #expect(actual == expected)
    }

    @Test("An empty value describes as empty")
    func describesEmpty() {
        let expected: String = ""

        let actual = Either<Int, String>("").description

        #expect(actual == expected)
    }

    @Test("A side that isn't CustomStringConvertible describes as String(describing:) gives it")
    func describesAnyValue() {
        struct Point {
            let column: Int
            let row: Int
        }
        let point = Point(column: 1, row: 2)
        let expectedLeft: String = String(describing: point)
        let expectedRight: String = "7"

        let actualLeft = Either<Point, Int>(point).description
        let actualRight = Either<Point, Int>(7).description

        #expect(actualLeft == expectedLeft)
        #expect(actualRight == expectedRight)
    }

    @Test("A thrown left error is caught with its side")
    func throwsLeft() {
        func load() throws(Either<NotFound, Corrupt>) { throw .left(NotFound()) }
        let expected = NotFound()

        do {
            try load()
            Issue.record("load() returned")
        } catch {
            #expect(error.leftValue == expected)
            #expect(error.rightValue == nil)
        }
    }

    @Test("A thrown right error is caught with its side")
    func throwsRight() {
        func load() throws(Either<NotFound, Corrupt>) { throw .right(Corrupt(offset: 12)) }
        let expected = Corrupt(offset: 12)

        do {
            try load()
            Issue.record("load() returned")
        } catch {
            #expect(error.leftValue == nil)
            #expect(error.rightValue == expected)
        }
    }

    @Test("An Either error thrown untyped casts back to its side")
    func throwsUntyped() {
        func load() throws { throw Either<NotFound, Corrupt>.right(Corrupt(offset: 3)) }
        let expected = Corrupt(offset: 3)

        do {
            try load()
            Issue.record("load() returned")
        } catch let error as Either<NotFound, Corrupt> {
            #expect(error.rightValue == expected)
        } catch {
            Issue.record("caught \(error), not an Either")
        }
    }

    @Test("A left's id is its value's id")
    func leftID() {
        let either = Either<User, Team>(User(id: 7))
        let expected: Int = 7

        let actual = either.id

        #expect(actual == expected)
    }

    @Test("A right's id is its value's id")
    func rightID() {
        let either = Either<User, Team>(Team(id: 9))
        let expected: Int = 9

        let actual = either.id

        #expect(actual == expected)
    }
}
