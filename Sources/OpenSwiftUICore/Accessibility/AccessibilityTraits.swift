// Copyright (C) 2026 Lubos Dolezel

/// A set of traits that describe an accessibility element's behavior and role.
@available(OpenSwiftUI_v1_0, *)
public struct AccessibilityTraits: SetAlgebra, Sendable {
    private var bits: UInt64

    private init(bits: UInt64) {
        self.bits = bits
    }

    public init() {
        self.init(bits: 0)
    }

    public static let isButton = Self(bits: 1 << 0)
    public static let isHeader = Self(bits: 1 << 1)
    public static let isSelected = Self(bits: 1 << 2)
    public static let isLink = Self(bits: 1 << 3)
    public static let isSearchField = Self(bits: 1 << 4)
    public static let isImage = Self(bits: 1 << 5)
    public static let playsSound = Self(bits: 1 << 6)
    public static let isKeyboardKey = Self(bits: 1 << 7)
    public static let isStaticText = Self(bits: 1 << 8)
    public static let isSummaryElement = Self(bits: 1 << 9)
    public static let updatesFrequently = Self(bits: 1 << 10)
    public static let startsMediaSession = Self(bits: 1 << 11)
    public static let allowsDirectInteraction = Self(bits: 1 << 12)
    public static let causesPageTurn = Self(bits: 1 << 13)
    public static let isModal = Self(bits: 1 << 14)

    @available(OpenSwiftUI_v5_0, *)
    public static let isTabBar = Self(bits: 1 << 22)

    @available(OpenSwiftUI_v5_0, *)
    public static let isToggle = Self(bits: 1 << 29)

    public func contains(_ member: Self) -> Bool {
        bits & member.bits == member.bits
    }

    public func union(_ other: Self) -> Self {
        Self(bits: bits | other.bits)
    }

    public mutating func formUnion(_ other: Self) {
        bits |= other.bits
    }

    public func intersection(_ other: Self) -> Self {
        Self(bits: bits & other.bits)
    }

    public mutating func formIntersection(_ other: Self) {
        bits &= other.bits
    }

    public func symmetricDifference(_ other: Self) -> Self {
        Self(bits: bits ^ other.bits)
    }

    public mutating func formSymmetricDifference(_ other: Self) {
        bits ^= other.bits
    }

    @discardableResult
    public mutating func insert(_ newMember: Self) -> (inserted: Bool, memberAfterInsert: Self) {
        let changed = !contains(newMember)
        formUnion(newMember)
        return (changed, self)
    }

    @discardableResult
    public mutating func remove(_ member: Self) -> Self? {
        bits &= ~member.bits
        return self
    }

    @discardableResult
    public mutating func update(with newMember: Self) -> Self? {
        formIntersection(newMember)
        return bits == 0 ? nil : self
    }
}
