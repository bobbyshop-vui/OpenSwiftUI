// Copyright (C) 2026 Lubos Dolezel

/// A set of view types that may be pinned to the bounds of a scroll view.
@available(OpenSwiftUI_v2_0, *)
public struct PinnedScrollableViews: OptionSet, Sendable {
    /// The raw value of the option set.
    public let rawValue: UInt32

    /// Creates a set of pinned view kinds from a raw value.
    public init(rawValue: UInt32) {
        self.rawValue = rawValue
    }

    /// Pin the headers of sections.
    public static let sectionHeaders = PinnedScrollableViews(rawValue: 1 << 0)

    /// Pin the footers of sections.
    public static let sectionFooters = PinnedScrollableViews(rawValue: 1 << 1)
}
