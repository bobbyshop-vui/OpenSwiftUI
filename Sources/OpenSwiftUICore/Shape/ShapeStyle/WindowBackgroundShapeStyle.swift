// Copyright (C) 2026 Lubos Dolezel

extension ShapeStyle where Self == WindowBackgroundShapeStyle {
    /// A style that fills with the background color of the window the view is in.
    ///
    /// For information about how to use shape styles, see ``ShapeStyle``.
    @_alwaysEmitIntoClient
    public static var windowBackground: WindowBackgroundShapeStyle { .init() }
}

/// A shape style that is the color of the window background.
///
/// The color follows the color scheme and the contrast of the environment; it is a fixed approximation of
/// the platform's window background, not the platform's own color.
@available(OpenSwiftUI_v5_0, *)
public struct WindowBackgroundShapeStyle: ShapeStyle {
    /// Creates a new window background shape style instance.
    public init() {}

    public func _apply(to shape: inout _ShapeStyle_Shape) {
        let environment = shape.environment
        let dark = environment.colorScheme != .light
        let white = dark ? 30.0 / 255 : 236.0 / 255
        Color(.sRGB, red: white, green: white, blue: white, opacity: 1)._apply(to: &shape)
    }

    public static func _apply(to type: inout _ShapeStyle_ShapeType) {
        type.result = .bool(true)
    }

    public typealias Resolved = Never
}
