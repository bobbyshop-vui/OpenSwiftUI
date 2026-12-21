// Copyright (C) 2026 Lubos Dolezel

public import OpenSwiftUICore

/// A button style that gives a button a translucent capsule platter.
///
/// Stub: the glass material itself (its refraction and lensing) is not established; the platter is a
/// capsule filled the way `BorderedButtonStyle` fills its platter.
@available(OpenSwiftUI_v7_0, *)
public struct GlassButtonStyle: PrimitiveButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        BorderedButtonSurface(label: configuration.label, role: configuration.role, action: configuration.trigger, prominent: false)
            .buttonBorderShape(.capsule)
    }
}

/// A button style that gives a button a prominent, tinted capsule platter.
///
/// Stub: the glass material itself is not established; the platter is a capsule filled the way
/// `BorderedProminentButtonStyle` fills its platter.
@available(OpenSwiftUI_v7_0, *)
public struct GlassProminentButtonStyle: PrimitiveButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        BorderedButtonSurface(label: configuration.label, role: configuration.role, action: configuration.trigger, prominent: true)
            .buttonBorderShape(.capsule)
    }
}

@available(OpenSwiftUI_v7_0, *)
extension PrimitiveButtonStyle where Self == GlassButtonStyle {
    public static var glass: GlassButtonStyle { GlassButtonStyle() }
}

@available(OpenSwiftUI_v7_0, *)
extension PrimitiveButtonStyle where Self == GlassProminentButtonStyle {
    public static var glassProminent: GlassProminentButtonStyle { GlassProminentButtonStyle() }
}
