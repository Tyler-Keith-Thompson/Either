// The tests run on the Mac; Linux builds this target empty, without the view-test packages.
#if os(macOS)
import EitherModule
import EitherUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite(.serialized, .timeLimit(.minutes(1)))
struct EitherViewTests {
    @Test("A left shows the left view and not the right")
    func showsLeft() throws {
        let sut = Either<Text, Image>.left(Text("a"))
        let expected: String = "a"

        let actual = try sut.inspect().find(ViewType.Text.self).string()

        #expect(actual == expected)
        #expect(throws: (any Error).self) { try sut.inspect().find(ViewType.Image.self) }
    }

    @Test("A right shows the right view and not the left")
    func showsRight() throws {
        let sut = Either<Text, Image>.right(Image(systemName: "star"))
        let expected: String = "star"

        let actual = try sut.inspect().find(ViewType.Image.self).actualImage().name()

        #expect(actual == expected)
        #expect(throws: (any Error).self) { try sut.inspect().find(ViewType.Text.self) }
    }

    @Test("With one view type on both sides, the case alone picks the view")
    func sameTypeOnBothSides() throws {
        let left = Either<Text, Text>.left(Text("left"))
        let right = Either<Text, Text>.right(Text("right"))
        let expectedLeft: String = "left"
        let expectedRight: String = "right"

        let actualLeft = try left.inspect().find(ViewType.Text.self).string()
        let actualRight = try right.inspect().find(ViewType.Text.self).string()

        #expect(actualLeft == expectedLeft)
        #expect(actualRight == expectedRight)
    }

    @Test("A hosted Either shows its side")
    func hosted() async throws {
        let sut = Either<Text, Image>.left(Text("hosted"))
        let expected: String = "hosted"

        try await ViewHosting.host(sut) {
            let actual = try sut.inspect().find(text: expected).string()

            #expect(actual == expected)
        }
    }
}
#endif
