extension Either: Identifiable where Left: Identifiable, Right: Identifiable, Left.ID == Right.ID {
    /// The id of the value present.
    ///
    /// The id doesn't name the side: a left and a right whose values share an id share it too.
    public var id: Left.ID {
        switch self {
        case .left(let value): value.id
        case .right(let value): value.id
        }
    }
}
