// Copyright (C) 2026 Lubos Dolezel

#if os(macOS)
public import AppKit
public import OpenSwiftUICore

/// An action that runs a closure with the window the interface is shown in.
///
/// Stub: the window the calling view is in is not established; the closure receives the application's key
/// window, or its main window when there is no key window, and `nil` when there is neither.
@available(OpenSwiftUI_v3_0, *)
public struct WithCurrentWindowAction {
    /// Calls the closure with the current window, on the main thread.
    @MainActor
    public func callAsFunction(_ action: (NSWindow?) -> Void) {
        action(NSApplication.shared.keyWindow ?? NSApplication.shared.mainWindow)
    }
}

private struct WithCurrentWindowKey: EnvironmentKey {
    static var defaultValue: WithCurrentWindowAction { WithCurrentWindowAction() }
}

@available(OpenSwiftUI_v3_0, *)
extension EnvironmentValues {
    /// The action that runs a closure with the current window.
    public var withCurrentWindow: WithCurrentWindowAction {
        get { self[WithCurrentWindowKey.self] }
        set { self[WithCurrentWindowKey.self] = newValue }
    }
}
#endif
