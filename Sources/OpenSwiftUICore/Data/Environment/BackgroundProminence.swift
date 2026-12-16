// Copyright (C) 2026 Lubos Dolezel

/// The prominence of a background underneath foreground content.
@available(OpenSwiftUI_v5_0, *)
public struct BackgroundProminence: Hashable, Sendable {
    private let isIncreased: Bool

    public static let standard = Self(isIncreased: false)
    public static let increased = Self(isIncreased: true)
}

@available(OpenSwiftUI_v5_0, *)
private struct BackgroundProminenceKey: EnvironmentKey {
    static var defaultValue: BackgroundProminence { .standard }
}

@available(OpenSwiftUI_v5_0, *)
extension EnvironmentValues {
    public var backgroundProminence: BackgroundProminence {
        get { self[BackgroundProminenceKey.self] }
        set { self[BackgroundProminenceKey.self] = newValue }
    }
}
