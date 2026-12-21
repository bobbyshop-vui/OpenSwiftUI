// Copyright (C) 2026 Lubos Dolezel

#if os(macOS)
public import OpenSwiftUICore

@available(OpenSwiftUI_v3_0, *)
extension View {
    /// Creates a focus scope that the `prefersDefaultFocus(_:in:)` modifiers of the views inside it name.
    ///
    /// Stub: the namespace is recorded in the environment of the view's content; the focus system of the
    /// hosting window does not consult it, so it does not yet decide which view receives focus first.
    ///
    /// - Parameter namespace: A namespace created with `@Namespace`.
    nonisolated public func focusScope(_ namespace: Namespace.ID) -> some View {
        environment(\.focusScopeNamespace, namespace)
    }

    /// Indicates whether this view prefers to be the default focused view in the focus scope of `namespace`.
    ///
    /// Stub: the preference is recorded as a trait of the view; the focus system of the hosting window does
    /// not consult it, so it does not yet decide which view receives focus first.
    ///
    /// - Parameters:
    ///   - prefersDefaultFocus: Whether the view prefers to be the default focused view.
    ///   - namespace: The namespace of the focus scope the preference is for.
    nonisolated public func prefersDefaultFocus(_ prefersDefaultFocus: Bool = true, in namespace: Namespace.ID) -> some View {
        _trait(PrefersDefaultFocusTraitKey.self, prefersDefaultFocus ? namespace : nil)
    }
}

private struct FocusScopeNamespaceKey: EnvironmentKey {
    static var defaultValue: Namespace.ID? { nil }
}

extension EnvironmentValues {
    /// The namespace of the focus scope the view is in.
    var focusScopeNamespace: Namespace.ID? {
        get { self[FocusScopeNamespaceKey.self] }
        set { self[FocusScopeNamespaceKey.self] = newValue }
    }
}

/// The namespace of the focus scope in which a view prefers to be the default focus.
private struct PrefersDefaultFocusTraitKey: _ViewTraitKey {
    static var defaultValue: Namespace.ID? { nil }
}
#endif
