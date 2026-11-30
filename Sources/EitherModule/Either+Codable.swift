extension Either: Encodable where Left: Encodable, Right: Encodable {
    /// Encodes the value present as itself, with nothing added for its side.
    ///
    /// ```swift
    /// try JSONEncoder().encode(Either<Int, String>("a"))  // "a"
    /// ```
    ///
    /// - Parameter encoder: The encoder to write to.
    /// - Throws: Whatever error encoding the value present throws.
    public func encode(to encoder: any Encoder) throws {
        switch self {
        case .left(let value): try value.encode(to: encoder)
        case .right(let value): try value.encode(to: encoder)
        }
    }
}

extension Either: Decodable where Left: Decodable, Right: Decodable {
    /// Decodes a left if the data decodes as `Left`, otherwise a right.
    ///
    /// The left wins: data that decodes as both sides comes back a left.
    ///
    /// ```swift
    /// try JSONDecoder().decode(Either<Int, Double>.self, from: Data("1".utf8))  // .left(1)
    /// ```
    ///
    /// - Parameter decoder: The decoder to read from.
    /// - Throws: `DecodingError.typeMismatch` when the data decodes as neither side; its
    ///   description names both sides' errors.
    public init(from decoder: any Decoder) throws {
        // Decodable's requirement throws `any Error`, so the house rule's typed errors can't
        // apply here; DecodingError is what a Codable caller already handles.
        let leftError: any Error
        do {
            self = .left(try Left(from: decoder))
            return
        } catch {
            leftError = error
        }
        do {
            self = .right(try Right(from: decoder))
        } catch {
            throw DecodingError.typeMismatch(
                Self.self,
                DecodingError.Context(
                    codingPath: decoder.codingPath,
                    debugDescription: "Decoded as neither \(Left.self) (\(leftError)) nor \(Right.self) (\(error)).",
                    underlyingError: error
                )
            )
        }
    }
}
