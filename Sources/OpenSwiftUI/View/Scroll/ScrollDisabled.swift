// Copyright (C) 2026 Lubos Dolezel

#if os(macOS)
public import OpenSwiftUICore

private struct ScrollEnabledKey: EnvironmentKey {
    static let defaultValue = true
}

extension EnvironmentValues {
    var scrollInputEnabled: Bool {
        get { self[ScrollEnabledKey.self] }
        set { self[ScrollEnabledKey.self] = newValue }
    }

    /// Indicates whether scrollable descendants accept user scrolling.
    @available(OpenSwiftUI_v4_0, *)
    public var isScrollEnabled: Bool {
        get { scrollInputEnabled }
        set { scrollInputEnabled = newValue }
    }
}

extension View {
    /// Disables scrolling for scrollable views in this view hierarchy.
    @available(OpenSwiftUI_v4_0, *)
    nonisolated public func scrollDisabled(_ disabled: Bool) -> some View {
        transformEnvironment(\.isScrollEnabled) { $0 = $0 && !disabled }
    }
}
#endif
