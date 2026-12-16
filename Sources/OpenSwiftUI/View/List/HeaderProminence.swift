// Copyright (C) 2026 Lubos Dolezel

public import OpenSwiftUICore

/// The prominence to apply to section headers.
@available(OpenSwiftUI_v3_0, *)
public enum Prominence: Hashable, Sendable {
    case standard
    case increased
}

@available(OpenSwiftUI_v3_0, *)
private struct HeaderProminenceKey: EnvironmentKey {
    static var defaultValue: Prominence { .standard }
}

@available(OpenSwiftUI_v3_0, *)
extension EnvironmentValues {
    public var headerProminence: Prominence {
        get { self[HeaderProminenceKey.self] }
        set { self[HeaderProminenceKey.self] = newValue }
    }
}

@available(OpenSwiftUI_v3_0, *)
extension View {
    nonisolated public func headerProminence(_ prominence: Prominence) -> some View {
        environment(\.headerProminence, prominence)
    }
}
