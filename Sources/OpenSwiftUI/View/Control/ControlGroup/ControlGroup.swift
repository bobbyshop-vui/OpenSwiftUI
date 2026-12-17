// Copyright (C) 2026 Lubos Dolezel

public import OpenSwiftUICore

/// Groups related controls under one style.
@available(OpenSwiftUI_v3_0, *)
public struct ControlGroup<Content: View> {
    private let content: Content

    nonisolated public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
}

@available(OpenSwiftUI_v3_0, *)
extension ControlGroup: View {
    public var body: some View {
        ResolvedControlGroupStyle()
            .viewAlias(ControlGroupStyleConfiguration.Content.self) { content }
            .optionalViewAlias(ControlGroupStyleConfiguration.Label.self) {
                (content as? any ControlGroupLabelSource)?.groupLabel
            }
    }
}

@available(*, unavailable)
extension ControlGroup: Sendable {}

@available(OpenSwiftUI_v4_0, *)
extension ControlGroup {
    nonisolated public init<C: View, L: View>(@ViewBuilder content: () -> C, @ViewBuilder label: () -> L)
    where Content == LabeledControlGroupContent<C, L> {
        self.init { LabeledControlGroupContent(content: content(), label: label()) }
    }

    nonisolated public init<C: View>(_ title: LocalizedStringKey, @ViewBuilder content: () -> C)
    where Content == LabeledControlGroupContent<C, Text> {
        self.init(content: content) { Text(title) }
    }

    @_disfavoredOverload
    nonisolated public init<C: View, S: StringProtocol>(_ title: S, @ViewBuilder content: () -> C)
    where Content == LabeledControlGroupContent<C, Text> {
        self.init(content: content) { Text(title) }
    }
}

@MainActor
private protocol ControlGroupLabelSource {
    var groupLabel: AnyView { get }
}

/// The controls and label supplied to a labeled control group.
@available(OpenSwiftUI_v4_0, *)
public struct LabeledControlGroupContent<Content: View, Label: View> {
    private let content: Content
    private let label: Label

    nonisolated init(content: Content, label: Label) {
        self.content = content
        self.label = label
    }
}

@available(OpenSwiftUI_v4_0, *)
extension LabeledControlGroupContent: View {
    public var body: some View { content }
}

@available(OpenSwiftUI_v4_0, *)
extension LabeledControlGroupContent: ControlGroupLabelSource {
    fileprivate var groupLabel: AnyView { AnyView(label) }
}

@available(*, unavailable)
extension LabeledControlGroupContent: Sendable {}
