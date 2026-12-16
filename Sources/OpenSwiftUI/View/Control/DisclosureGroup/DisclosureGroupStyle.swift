// Copyright (C) 2026 Lubos Dolezel

public import OpenSwiftUICore

/// Controls the appearance and interaction of disclosure groups.
@available(OpenSwiftUI_v4_0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@MainActor
@preconcurrency
public protocol DisclosureGroupStyle {
    associatedtype Body: View
    typealias Configuration = DisclosureGroupStyleConfiguration

    @ViewBuilder
    func makeBody(configuration: Configuration) -> Body
}

@available(OpenSwiftUI_v4_0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public struct DisclosureGroupStyleConfiguration {
    public struct Label: ViewAlias {}
    public struct Content: ViewAlias {}

    public let label: Label
    public let content: Content
    @Binding public var isExpanded: Bool

    init(isExpanded: Binding<Bool>) {
        label = Label()
        content = Content()
        _isExpanded = isExpanded
    }
}

@available(*, unavailable)
extension DisclosureGroupStyleConfiguration: Sendable {}

@available(*, unavailable)
extension DisclosureGroupStyleConfiguration.Label: Sendable {}

@available(*, unavailable)
extension DisclosureGroupStyleConfiguration.Content: Sendable {}

@available(OpenSwiftUI_v4_0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public struct AutomaticDisclosureGroupStyle: DisclosureGroupStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        DisclosureGroupControl(isExpanded: configuration.$isExpanded,
                               label: configuration.label, content: configuration.content)
    }
}

@available(OpenSwiftUI_v4_0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension DisclosureGroupStyle where Self == AutomaticDisclosureGroupStyle {
    public static var automatic: Self { .init() }
}

@available(OpenSwiftUI_v4_0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension View {
    nonisolated public func disclosureGroupStyle<S>(_ style: S) -> some View where S: DisclosureGroupStyle {
        modifier(DisclosureGroupStyleModifier(style: style))
    }
}

@available(OpenSwiftUI_v4_0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
struct DisclosureGroupStyleModifier<Style: DisclosureGroupStyle>: StyleModifier {
    var style: Style

    init(style: Style) {
        self.style = style
    }

    func styleBody(configuration: DisclosureGroupStyleConfiguration) -> Style.Body {
        style.makeBody(configuration: configuration)
    }
}

@available(OpenSwiftUI_v4_0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
struct ResolvedDisclosureGroupStyle: StyleableView {
    var configuration: DisclosureGroupStyleConfiguration

    static var defaultStyleModifier: DisclosureGroupStyleModifier<AutomaticDisclosureGroupStyle> {
        DisclosureGroupStyleModifier(style: AutomaticDisclosureGroupStyle())
    }
}
