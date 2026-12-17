// Copyright (C) 2026 Lubos Dolezel

import Foundation
public import OpenSwiftUICore

@available(OpenSwiftUI_v3_0, *)
public struct BorderedButtonStyle: PrimitiveButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        BorderedButtonSurface(label: configuration.label, role: configuration.role, action: configuration.trigger, prominent: false)
    }
}

@available(OpenSwiftUI_v3_0, *)
extension PrimitiveButtonStyle where Self == BorderedButtonStyle {
    public static var bordered: Self { .init() }
}

private struct BorderedButtonProminenceKey: EnvironmentKey {
    static var defaultValue: Bool? { nil }
}

extension EnvironmentValues {
    var borderedButtonProminence: Bool? {
        get { self[BorderedButtonProminenceKey.self] }
        set { self[BorderedButtonProminenceKey.self] = newValue }
    }
}

@available(OpenSwiftUI_v3_0, *)
struct BorderedButtonSurface<Label: View>: View {
    let label: Label
    let role: ButtonRole?
    let action: () -> Void
    let prominent: Bool

    @Environment(\._buttonBorderShape) private var borderShape
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.groupedButtonMetrics) private var groupMetrics

    var body: some View {
        let platter = Platter(borderShape: borderShape)
        let accent = role == .destructive ? Color.red : Color.accentColor
        styledLabel
            .padding(.horizontal, groupMetrics?.horizontalInset ?? 8)
            .padding(.vertical, groupMetrics == nil ? 4 : 0)
            .frame(height: groupMetrics?.height)
            .background(platter.fill(prominent ? accent : Color.primary.opacity(0.12)))
            .opacity(isEnabled ? 1 : 0.5)
            .onTapGesture {
                if isEnabled { action() }
            }
    }

    @ViewBuilder
    private var styledLabel: some View {
        if prominent {
            if #available(OpenSwiftUI_v5_0, *) {
                label.environment(\.backgroundProminence, .increased)
            } else {
                label.foregroundColor(.white)
            }
        } else if role == .destructive {
            label.foregroundColor(.red)
        } else {
            label
        }
    }

    private struct Platter: Shape {
        let borderShape: ButtonBorderShape

        nonisolated func path(in rect: CGRect) -> Path {
            borderShape.platterPath(in: rect, defaultRadius: 6)
        }
    }
}
