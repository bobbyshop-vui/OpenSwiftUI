// Copyright (C) 2026 Lubos Dolezel

package import OpenAttributeGraphShims

// MARK: - _ContentShapeKindModifier

/// A modifier that sets the content shape of its view for the given kinds.
///
/// Stub: only the interaction kind has an effect (the shape is the hit-testing shape of the view, as
/// `_ContentShapeModifier` makes it); how the other kinds change drawing and previews is not established, so
/// a modifier for another kind alone leaves the view as it was.
@available(OpenSwiftUI_v3_0, *)
@frozen
public struct _ContentShapeKindModifier<ContentShape>: ViewModifier, MultiViewModifier, PrimitiveViewModifier where ContentShape: Shape {
    public var shape: ContentShape

    public var eoFill: Bool

    public var kind: ContentShapeKinds

    @inlinable
    nonisolated public init(shape: ContentShape, eoFill: Bool = false, kind: ContentShapeKinds) {
        self.shape = shape
        self.eoFill = eoFill
        self.kind = kind
    }

    nonisolated public static func _makeView(
        modifier: _GraphValue<Self>,
        inputs: _ViewInputs,
        body: @escaping (_Graph, _ViewInputs) -> _ViewOutputs
    ) -> _ViewOutputs {
        let interaction = Attribute(InteractionShape(modifier: modifier.value))
        return _ContentShapeModifier<ContentShape>._makeView(modifier: _GraphValue(interaction), inputs: inputs, body: body)
    }

    private struct InteractionShape: Rule {
        @Attribute var modifier: _ContentShapeKindModifier

        var value: _ContentShapeModifier<ContentShape> {
            _ContentShapeModifier(shape: modifier.shape, eoFill: modifier.eoFill)
        }
    }

    public typealias Body = Never
}

@available(*, unavailable)
extension _ContentShapeKindModifier: Sendable {}

@available(OpenSwiftUI_v3_0, *)
extension View {
    /// Sets the content shape for this view for the given kinds.
    ///
    /// - Parameters:
    ///   - kind: The kinds of content shape to set.
    ///   - shape: The shape to use.
    ///   - eoFill: A Boolean that indicates whether the shape is interpreted with the even-odd winding number rule.
    @inlinable
    nonisolated public func contentShape<S>(_ kind: ContentShapeKinds, _ shape: S, eoFill: Bool = false) -> some View where S: Shape {
        modifier(_ContentShapeKindModifier(shape: shape, eoFill: eoFill, kind: kind))
    }
}

// MARK: - ContentShapeKinds.focusEffect

@available(OpenSwiftUI_v3_0, *)
extension ContentShapeKinds {
    /// The kind for the shape of the system focus effect.
    ///
    /// When using this kind, only the focus effect's shape is affected. To control the shape used to hit-test
    /// the view, use the ``interaction`` kind.
    @available(watchOS, unavailable)
    public static let focusEffect = ContentShapeKinds(rawValue: 1 << 5)
}
