// Copyright (C) 2026 Lubos Dolezel

/// The sizing behavior of the buttons in a view hierarchy.
@available(OpenSwiftUI_v7_0, *)
public struct ButtonSizing: Hashable, Sendable {
    enum Kind: Hashable, Sendable {
        case automatic
        case flexible
        case fitted
    }

    let kind: Kind

    /// The sizing behavior that suits the button's style and context.
    public static var automatic: ButtonSizing { ButtonSizing(kind: .automatic) }

    /// Buttons grow to fill the space their container proposes.
    public static var flexible: ButtonSizing { ButtonSizing(kind: .flexible) }

    /// Buttons are as large as their label needs.
    public static var fitted: ButtonSizing { ButtonSizing(kind: .fitted) }
}

private struct ButtonSizingKey: EnvironmentKey {
    static var defaultValue: ButtonSizing { .automatic }
}

@available(OpenSwiftUI_v7_0, *)
extension EnvironmentValues {
    /// The sizing behavior of the buttons in the environment.
    public internal(set) var buttonSizing: ButtonSizing {
        get { self[ButtonSizingKey.self] }
        set { self[ButtonSizingKey.self] = newValue }
    }
}

@available(OpenSwiftUI_v7_0, *)
extension View {
    /// Sets the sizing behavior of the buttons in this view.
    nonisolated public func buttonSizing(_ sizing: ButtonSizing) -> some View {
        environment(\.buttonSizing, sizing)
    }
}
