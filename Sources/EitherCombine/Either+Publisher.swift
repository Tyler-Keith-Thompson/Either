#if canImport(Combine)
import Combine
import EitherModule

extension Either: Publisher
where Left: Publisher, Right: Publisher, Left.Output == Right.Output, Left.Failure == Right.Failure {
    /// The values both sides publish.
    public typealias Output = Left.Output
    /// The error both sides fail with.
    public typealias Failure = Left.Failure

    /// Subscribes `subscriber` to the publisher present.
    ///
    /// The subscriber sees exactly what that publisher sends: its values, then its completion.
    ///
    /// ```swift
    /// let source: Either<Just<Int>, Empty<Int, Never>> = .left(Just(1))
    /// source.sink { print($0) }  // 1
    /// ```
    ///
    /// - Parameter subscriber: The subscriber to attach.
    public func receive<Downstream: Subscriber>(subscriber: Downstream)
    where Downstream.Input == Output, Downstream.Failure == Failure {
        switch self {
        case .left(let publisher): publisher.receive(subscriber: subscriber)
        case .right(let publisher): publisher.receive(subscriber: subscriber)
        }
    }
}
#endif
