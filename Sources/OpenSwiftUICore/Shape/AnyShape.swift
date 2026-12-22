// Copyright (C) 2026 Lubos Dolezel

public import Foundation

/// A type-erased shape.
///
/// The wrapped shape's animatable data is not forwarded, so a change to it is not interpolated.
@available(OpenSwiftUI_v4_0, *)
public struct AnyShape: Shape {
    private let shape: any Shape

    public init<S: Shape>(_ shape: S) {
        self.shape = shape
    }

    nonisolated public func path(in rect: CGRect) -> Path {
        shape.path(in: rect)
    }

    nonisolated public var layoutDirectionBehavior: LayoutDirectionBehavior {
        shape.layoutDirectionBehavior
    }

    nonisolated public func sizeThatFits(_ proposal: ProposedViewSize) -> CGSize {
        shape.sizeThatFits(proposal)
    }
}
