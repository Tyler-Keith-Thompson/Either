/// An Either of two errors is an error, so a function can throw one of two error types.
///
/// ```swift
/// func load() throws(Either<NotFound, Corrupt>) { throw .left(NotFound()) }
/// ```
extension Either: Error where Left: Error, Right: Error {}
