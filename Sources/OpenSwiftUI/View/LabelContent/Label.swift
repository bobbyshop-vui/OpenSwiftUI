// Copyright (C) 2026 Lubos Dolezel

public import OpenSwiftUICore

/// A title and an icon presented together.
@available(OpenSwiftUI_v2_0, *)
public struct Label<Title, Icon>: View where Title: View, Icon: View {
    var title: Title
    var icon: Icon

    nonisolated public init(@ViewBuilder title: () -> Title, @ViewBuilder icon: () -> Icon) {
        self.title = title()
        self.icon = icon()
    }

    public var body: some View {
        ResolvedLabelStyle(configuration: LabelStyleConfiguration())
            .viewAlias(LabelStyleConfiguration.Title.self) { title }
            .viewAlias(LabelStyleConfiguration.Icon.self) { icon }
    }
}

@available(OpenSwiftUI_v2_0, *)
extension Label where Title == Text, Icon == Image {
    nonisolated public init(_ titleKey: LocalizedStringKey, systemImage: String) {
        self.init { Text(titleKey) } icon: { Image(systemName: systemImage) }
    }

    @_disfavoredOverload
    nonisolated public init<S>(_ title: S, systemImage: String) where S: StringProtocol {
        self.init { Text(title) } icon: { Image(systemName: systemImage) }
    }

    nonisolated public init(_ titleKey: LocalizedStringKey, image: String) {
        self.init { Text(titleKey) } icon: { Image(image) }
    }

    @_disfavoredOverload
    nonisolated public init<S>(_ title: S, image: String) where S: StringProtocol {
        self.init { Text(title) } icon: { Image(image) }
    }
}

@available(OpenSwiftUI_v2_0, *)
extension Label where Title == LabelStyleConfiguration.Title, Icon == LabelStyleConfiguration.Icon {
    nonisolated public init(_ configuration: LabelStyleConfiguration) {
        self.title = configuration.title
        self.icon = configuration.icon
    }
}

@available(*, unavailable)
extension Label: Sendable {}
