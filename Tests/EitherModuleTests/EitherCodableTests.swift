// Each test is self-contained: it builds its own values and states its own expectations, so it
// can be copied into another file and still run. Nothing here is shared but the imports.

import EitherModule
import EitherTestSupport
import Foundation
import Testing

@Suite("Either: Codable", .tags(.conformance))
struct EitherCodableTests {
    struct Point: Codable, Equatable {
        let column: Int
        let row: Int
    }

    @Test("A left encodes as its value alone")
    func encodesLeft() throws {
        let sut = Either<Int, String>(7)
        let expected: String? = "7"

        let actual = String(bytes: try JSONEncoder().encode(sut), encoding: .utf8)

        #expect(actual == expected)
    }

    @Test("A right encodes as its value alone")
    func encodesRight() throws {
        let sut = Either<Int, String>("a")
        let expected: String? = #""a""#

        let actual = String(bytes: try JSONEncoder().encode(sut), encoding: .utf8)

        #expect(actual == expected)
    }

    @Test("A left and a right survive a JSON round trip")
    func roundTrip() throws {
        let left = Either<Int, String>(7)
        let right = Either<Int, String>("seven")

        let actualLeft = try JSONDecoder().decode(Either<Int, String>.self, from: JSONEncoder().encode(left))
        let actualRight = try JSONDecoder().decode(Either<Int, String>.self, from: JSONEncoder().encode(right))

        #expect(actualLeft == left)
        #expect(actualRight == right)
    }

    @Test("A keyed value round-trips on either side")
    func keyedRoundTrip() throws {
        let right = Either<Int, Point>.right(Point(column: 1, row: 2))

        let actual = try JSONDecoder().decode(Either<Int, Point>.self, from: JSONEncoder().encode(right))

        #expect(actual == right)
    }

    @Test("Data that decodes as both sides decodes as a left")
    func leftWins() throws {
        let data = Data("1".utf8)
        let expected = Either<Int, Double>.left(1)

        let actual = try JSONDecoder().decode(Either<Int, Double>.self, from: data)

        #expect(actual == expected)
    }

    @Test("Data only the right side reads decodes as a right")
    func fallsBackToRight() throws {
        let data = Data("1.5".utf8)
        let expected = Either<Int, Double>.right(1.5)

        let actual = try JSONDecoder().decode(Either<Int, Double>.self, from: data)

        #expect(actual == expected)
    }

    @Test("Data that decodes as neither side throws a type mismatch")
    func neitherSideThrows() {
        let data = Data("true".utf8)

        #expect {
            try JSONDecoder().decode(Either<Int, String>.self, from: data)
        } throws: { error in
            guard case DecodingError.typeMismatch(let type, _) = error else { return false }
            return type == Either<Int, String>.self
        }
    }

    @Test("Inside a keyed container, an Either decodes per field")
    func nestedInContainer() throws {
        struct Payload: Codable, Equatable {
            let id: Either<Int, String>
        }
        let data = Data(#"{"id":"abc"}"#.utf8)
        let expected = Payload(id: .right("abc"))

        let actual = try JSONDecoder().decode(Payload.self, from: data)

        #expect(actual == expected)
    }
}
