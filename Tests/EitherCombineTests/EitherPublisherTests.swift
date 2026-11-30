// Each test is self-contained: it builds its own values and states its own expectations, so it
// can be copied into another file and still run. Nothing here is shared but the imports.
// Combine is on Apple platforms alone; Linux builds this target empty.
#if canImport(Combine)
import Combine
import EitherCombine
import EitherModule
import Testing

@Suite("Either: Publisher")
struct EitherPublisherTests {
    struct Refused: Error, Equatable {}

    @Test("A left publisher's value and completion reach the subscriber")
    func leftPublishes() {
        let sut = Either<Just<Int>, Empty<Int, Never>>.left(Just(1))
        var values: [Int] = []
        var finished: Bool = false
        let expected: [Int] = [1]

        let cancellable = sut.sink(receiveCompletion: { _ in finished = true }, receiveValue: { values.append($0) })

        #expect(values == expected)
        #expect(finished)
        cancellable.cancel()
    }

    @Test("A right publisher's values reach the subscriber, and the left's don't")
    func rightPublishes() {
        let sut = Either<Just<Int>, Publishers.Sequence<[Int], Never>>.right(Publishers.Sequence(sequence: [2, 3]))
        var values: [Int] = []
        var finished: Bool = false
        let expected: [Int] = [2, 3]

        let cancellable = sut.sink(receiveCompletion: { _ in finished = true }, receiveValue: { values.append($0) })

        #expect(values == expected)
        #expect(finished)
        cancellable.cancel()
    }

    @Test("A right publisher's failure reaches the subscriber")
    func rightFails() {
        let sut = Either<Publishers.SetFailureType<Just<Int>, Refused>, Fail<Int, Refused>>.right(Fail(error: Refused()))
        var values: [Int] = []
        var failure: Refused?
        let expected = Refused()

        let cancellable = sut.sink(
            receiveCompletion: { completion in
                if case .failure(let error) = completion { failure = error }
            },
            receiveValue: { values.append($0) }
        )

        #expect(failure == expected)
        #expect(values.isEmpty)
        cancellable.cancel()
    }

    @Test("A left publisher that sends nothing finishes the subscriber with no values")
    func emptyLeft() {
        let sut = Either<Empty<Int, Never>, Just<Int>>.left(Empty())
        var values: [Int] = []
        var finished: Bool = false

        let cancellable = sut.sink(receiveCompletion: { _ in finished = true }, receiveValue: { values.append($0) })

        #expect(values.isEmpty)
        #expect(finished)
        cancellable.cancel()
    }
}
#endif
