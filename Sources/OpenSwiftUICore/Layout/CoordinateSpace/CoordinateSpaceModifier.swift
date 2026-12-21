// Copyright (C) 2026 Lubos Dolezel

package import OpenAttributeGraphShims

// MARK: - _CoordinateSpaceModifier

/// A modifier that gives the local coordinate space of its view a name, so that descendants can read geometry in it
/// (``GeometryProxy/frame(in:)``).
@available(OpenSwiftUI_v1_0, *)
@frozen
public struct _CoordinateSpaceModifier<Name>: ViewModifier, ViewInputsModifier, Equatable where Name: Hashable {
    public var name: Name

    @inlinable
    public init(name: Name) {
        self.name = name
    }

    nonisolated public static func _makeViewInputs(modifier: _GraphValue<Self>, inputs: inout _ViewInputs) {
        inputs.transform = Attribute(
            NamedSpaceTransform(
                modifier: modifier.value,
                transform: inputs.transform,
                position: inputs.animatedPosition()
            )
        )
    }

    private struct NamedSpaceTransform: Rule, AsyncAttribute {
        @Attribute var modifier: _CoordinateSpaceModifier<Name>
        @Attribute var transform: ViewTransform
        @Attribute var position: ViewOrigin

        var value: ViewTransform {
            var transform = transform.withPosition(position)
            transform.appendCoordinateSpace(name: modifier.name)
            return transform
        }
    }

    public typealias Body = Never
}

@available(*, unavailable)
extension _CoordinateSpaceModifier: Sendable {}

// MARK: - View + coordinateSpace

@available(OpenSwiftUI_v1_0, *)
extension View {
    /// Assigns a name to the view's coordinate space, so other code can operate on dimensions like points and sizes
    /// relative to the named space.
    ///
    /// - Parameter name: A name used to identify this coordinate space.
    @available(*, deprecated, message: "use coordinateSpace(_:) instead")
    @inlinable
    nonisolated public func coordinateSpace<T>(name: T) -> some View where T: Hashable {
        modifier(_CoordinateSpaceModifier(name: name))
    }
}

@available(OpenSwiftUI_v5_0, *)
extension View {
    /// Assigns a name to the view's coordinate space, so other code can operate on dimensions like points and sizes
    /// relative to the named space.
    ///
    /// - Parameter name: A name used to identify this coordinate space.
    nonisolated public func coordinateSpace(_ name: NamedCoordinateSpace) -> some View {
        modifier(_CoordinateSpaceModifier(name: name.name.hashableName))
    }
}

extension CoordinateSpace.Name {
    fileprivate var hashableName: AnyHashable {
        switch self {
        case let .name(name): name
        case let .id(id): AnyHashable(id.value)
        }
    }
}
