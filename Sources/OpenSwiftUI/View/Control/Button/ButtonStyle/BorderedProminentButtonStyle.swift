public import OpenSwiftUICore

@available(OpenSwiftUI_v3_0, *)
public struct BorderedProminentButtonStyle: PrimitiveButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        BorderedButtonSurface(label: configuration.label, role: configuration.role, action: configuration.trigger, prominent: true)
    }
}

@available(OpenSwiftUI_v3_0, *)
extension PrimitiveButtonStyle where Self == BorderedProminentButtonStyle {
    public static var borderedProminent: Self { .init() }
}
