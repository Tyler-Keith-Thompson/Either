#if canImport(SwiftUI)
import EitherModule
import SwiftUI

extension Either: View where Left: View, Right: View {
    /// The view present: the left view for a left, the right view for a right.
    ///
    /// ```swift
    /// let status: Either<Text, ProgressView<EmptyView, EmptyView>> =
    ///     isLoaded ? .left(Text("Done")) : .right(ProgressView())
    /// ```
    @ViewBuilder public var body: some View {
        switch self {
        case .left(let view): view
        case .right(let view): view
        }
    }
}
#endif
