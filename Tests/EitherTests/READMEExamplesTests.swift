// The README's examples, verbatim, so the README cannot drift from the code.

import Either
import Testing

@Suite("README examples")
struct READMEExamplesTests {
    @Test("Usage")
    func usage() {
        let count = Either<Int, String>(3)
        let expectedLeft: Int? = 3
        let expectedRight: String? = nil
        #expect(count.leftValue == expectedLeft)
        #expect(count.rightValue == expectedRight)
    }
}
