// Copyright (C) 2026 Lubos Dolezel

public import Foundation

// MARK: - _HueRotationEffect

/// An effect that rotates the hues of a view's colors.
@available(OpenSwiftUI_v1_0, *)
@frozen
public struct _HueRotationEffect: RendererEffect, Equatable {

    public var angle: Angle

    @inlinable
    public init(angle: Angle) {
        self.angle = angle
    }

    public var animatableData: Angle.AnimatableData {
        get { angle.animatableData }
        set { angle.animatableData = newValue }
    }

    package var descriptionAttributes: [(name: String, value: String)] {
        [("angle", angle.degrees.description)]
    }

    package func effectValue(size: CGSize) -> DisplayList.Effect {
        .filter(.hueRotation(angle))
    }

    nonisolated public static func == (a: _HueRotationEffect, b: _HueRotationEffect) -> Bool {
        a.angle == b.angle
    }
}

// MARK: - View + hueRotation

@available(OpenSwiftUI_v1_0, *)
extension View {

    /// Applies a hue rotation effect to this view.
    ///
    /// Use hue rotation effect to shift all of the colors in a view according
    /// to the angle you specify.
    ///
    /// - Parameter angle: The hue rotation angle to apply to the colors in
    ///   this view.
    /// - Returns: A view that applies a hue rotation effect to its contents.
    @inlinable
    nonisolated public func hueRotation(_ angle: Angle) -> some View {
        modifier(_HueRotationEffect(angle: angle))
    }
}
