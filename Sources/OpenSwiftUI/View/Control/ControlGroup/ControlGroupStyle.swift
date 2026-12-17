// Copyright (C) 2026 Lubos Dolezel

import Foundation
public import OpenSwiftUICore

/// Controls the presentation of a group of controls.
@available(OpenSwiftUI_v3_0, *)
@MainActor
@preconcurrency
public protocol ControlGroupStyle {
    associatedtype Body: View
    typealias Configuration = ControlGroupStyleConfiguration

    @ViewBuilder
    func makeBody(configuration: Configuration) -> Body
}

@available(OpenSwiftUI_v3_0, *)
public struct ControlGroupStyleConfiguration {
    public struct Label: ViewAlias {}
    public struct Content: ViewAlias {}

    public let label: Label
    public let content: Content

    init() {
        label = Label()
        content = Content()
    }
}

@available(*, unavailable)
extension ControlGroupStyleConfiguration: Sendable {}

@available(*, unavailable)
extension ControlGroupStyleConfiguration.Label: Sendable {}

@available(*, unavailable)
extension ControlGroupStyleConfiguration.Content: Sendable {}

/// The default presentation for a control group.
@available(OpenSwiftUI_v3_0, *)
public struct AutomaticControlGroupStyle: ControlGroupStyle {
    nonisolated public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        #if os(macOS)
        GroupedNavigationControls(content: configuration.content)
        #else
        HStack { configuration.content }
        #endif
    }
}

/// Presents related navigation actions as separate, momentary controls.
@available(OpenSwiftUI_v3_0, *)
public struct NavigationControlGroupStyle: ControlGroupStyle {
    nonisolated public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        #if os(macOS)
        GroupedNavigationControls(content: configuration.content)
        #else
        HStack(spacing: 4) { configuration.content }
        #endif
    }
}

@available(OpenSwiftUI_v3_0, *)
extension ControlGroupStyle where Self == AutomaticControlGroupStyle {
    public static var automatic: Self { .init() }
}

@available(OpenSwiftUI_v3_0, *)
extension ControlGroupStyle where Self == NavigationControlGroupStyle {
    public static var navigation: Self { .init() }
}

@available(OpenSwiftUI_v3_0, *)
extension View {
    nonisolated public func controlGroupStyle<S>(_ style: S) -> some View where S: ControlGroupStyle {
        modifier(ControlGroupStyleModifier(style: style))
    }
}

@available(OpenSwiftUI_v3_0, *)
struct ControlGroupStyleModifier<Style: ControlGroupStyle>: StyleModifier {
    var style: Style

    init(style: Style) {
        self.style = style
    }

    func styleBody(configuration: ControlGroupStyleConfiguration) -> Style.Body {
        style.makeBody(configuration: configuration)
    }
}

@available(OpenSwiftUI_v3_0, *)
struct ResolvedControlGroupStyle: StyleableView {
    var configuration = ControlGroupStyleConfiguration()

    static var defaultStyleModifier: ControlGroupStyleModifier<AutomaticControlGroupStyle> {
        ControlGroupStyleModifier(style: AutomaticControlGroupStyle())
    }
}

struct GroupedButtonMetrics: Sendable {
    var height: CGFloat
    var horizontalInset: CGFloat
}

private struct GroupedButtonMetricsKey: EnvironmentKey {
    static var defaultValue: GroupedButtonMetrics? { nil }
}

extension EnvironmentValues {
    var groupedButtonMetrics: GroupedButtonMetrics? {
        get { self[GroupedButtonMetricsKey.self] }
        set { self[GroupedButtonMetricsKey.self] = newValue }
    }
}

#if os(macOS)
@available(OpenSwiftUI_v3_0, *)
private struct GroupedNavigationControls: View {
    let content: ControlGroupStyleConfiguration.Content
    @Environment(\.controlSize) private var controlSize

    var body: some View {
        let metrics = metrics
        HStack(spacing: 4) {
            content
                .buttonStyle(.bordered)
                .environment(\.groupedButtonMetrics, metrics)
        }
        .frame(height: metrics.height)
    }

    private var metrics: GroupedButtonMetrics {
        switch controlSize {
        case .mini: GroupedButtonMetrics(height: 16, horizontalInset: 6)
        case .small: GroupedButtonMetrics(height: 20, horizontalInset: 8)
        case .regular: GroupedButtonMetrics(height: 24, horizontalInset: 10)
        case .large: GroupedButtonMetrics(height: 28, horizontalInset: 12)
        case .extraLarge: GroupedButtonMetrics(height: 36, horizontalInset: 14)
        }
    }
}
#endif
