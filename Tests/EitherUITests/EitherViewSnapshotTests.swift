// The tests run on the Mac; Linux builds this target empty, without the view-test packages.
#if os(macOS)
import EitherModule
import EitherUI
import SnapshotTesting
import SwiftUI
import Testing

// ImageRenderer draws the view without a window, at a fixed scale, in the color scheme the test
// asks for, so a snapshot doesn't depend on the Mac's own appearance or display. macOS doesn't scale
// text with Dynamic Type, so the Mac pins light and dark only.
@MainActor
@Suite(.timeLimit(.minutes(1)))
struct EitherViewSnapshotTests {
    @Test(arguments: [ColorScheme.light, .dark])
    func aLeft(colorScheme: ColorScheme) throws {
        let sut = Either<Text, Label<Text, Image>>.left(Text("Left side").font(.title))
        let renderer = ImageRenderer(content: sut.padding().background(.background).environment(\.colorScheme, colorScheme))
        renderer.scale = 2

        let actual = try #require(renderer.nsImage)

        assertSnapshot(of: actual, as: .image(perceptualPrecision: 0.98), named: "\(colorScheme)")
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func aRight(colorScheme: ColorScheme) throws {
        let sut = Either<Text, Label<Text, Image>>.right(Label("Right side", systemImage: "arrow.right"))
        let renderer = ImageRenderer(content: sut.font(.title).padding().background(.background).environment(\.colorScheme, colorScheme))
        renderer.scale = 2

        let actual = try #require(renderer.nsImage)

        assertSnapshot(of: actual, as: .image(perceptualPrecision: 0.98), named: "\(colorScheme)")
    }
}
#endif
