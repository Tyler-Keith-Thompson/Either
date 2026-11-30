// The README's examples, verbatim, so the README cannot drift from the code.

import Either
import Testing

@Suite("README examples")
struct READMEExamplesTests {
    @Test("Usage")
    func usage() {
        let input = Either<Int, String>("forty-two")
        let length = input.mapRight { $0.count }  // .right(9)
        let summary = length.either(ifLeft: { "the number \($0)" }, ifRight: { "\($0) letters" })
        let expectedLength: Either<Int, Int> = .right(9)
        let expectedSummary: String = "9 letters"

        #expect(length == expectedLength)
        #expect(summary == expectedSummary)
    }
}
