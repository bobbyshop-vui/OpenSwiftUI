// Copyright (C) 2026 Lubos Dolezel

@available(OpenSwiftUI_v1_0, *)
extension View {
    /// Sets whether text in this view is autocorrected while it is edited.
    ///
    /// Stub: the value is recorded in the environment; AppKit text fields hosted by OpenSwiftUI do not
    /// consult it yet.
    ///
    /// - Parameter disable: `true` turns autocorrection off, `false` turns it on, `nil` leaves the setting of
    ///   the enclosing view.
    nonisolated public func disableAutocorrection(_ disable: Bool?) -> some View {
        environment(\.disableAutocorrection, disable)
    }
}

@available(OpenSwiftUI_v4_0, *)
extension View {
    /// Sets whether to disable autocorrection for text in this view.
    ///
    /// See ``disableAutocorrection(_:)`` for what is recorded.
    nonisolated public func autocorrectionDisabled(_ disable: Bool = true) -> some View {
        disableAutocorrection(disable)
    }
}

private struct DisableAutocorrectionKey: EnvironmentKey {
    static var defaultValue: Bool? { nil }
}

extension EnvironmentValues {
    /// Whether autocorrection is turned off for the view's text, or `nil` when no view has said.
    package var disableAutocorrection: Bool? {
        get { self[DisableAutocorrectionKey.self] }
        set { self[DisableAutocorrectionKey.self] = newValue }
    }
}
