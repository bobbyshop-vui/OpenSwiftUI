// Copyright (C) 2026 Lubos Dolezel

public import Foundation
public import OpenSwiftUICore

/// A shape used to draw the platter of a bordered button.
@available(OpenSwiftUI_v3_0, *)
public struct ButtonBorderShape: Equatable, Sendable {
    // Keep the associated radius in the payload of the single-payload enum.
    private enum Kind: Equatable, Sendable {
        case radius(CGFloat)
        case automatic
        case capsule
        case roundedRectangle
        case circle
    }

    private var kind: Kind

    public static let automatic = Self(kind: .automatic)
    public static let capsule = Self(kind: .capsule)
    public static let roundedRectangle = Self(kind: .roundedRectangle)
    public static let circle = Self(kind: .circle)

    public static func roundedRectangle(radius: CGFloat) -> Self {
        Self(kind: .radius(radius))
    }

    nonisolated func platterPath(in rect: CGRect, defaultRadius: CGFloat) -> Path {
        switch kind {
        case .automatic, .roundedRectangle:
            RoundedRectangle(cornerRadius: defaultRadius).path(in: rect)
        case .radius(let radius):
            RoundedRectangle(cornerRadius: max(0, radius)).path(in: rect)
        case .capsule:
            Capsule().path(in: rect)
        case .circle:
            Circle().path(in: rect)
        }
    }
}

@available(OpenSwiftUI_v5_0, *)
extension ButtonBorderShape: InsettableShape {
    nonisolated public func path(in rect: CGRect) -> Path {
        // A standalone shape has no button platter context.
        Path(rect)
    }

    nonisolated public func inset(by amount: CGFloat) -> some InsettableShape {
        _Inset(amount: amount)
    }

    @usableFromInline
    @frozen
    struct _Inset: InsettableShape {
        @usableFromInline
        var amount: CGFloat

        @inlinable
        nonisolated init(amount: CGFloat) {
            self.amount = amount
        }

        @usableFromInline
        nonisolated func path(in rect: CGRect) -> Path {
            Path(rect.insetBy(dx: amount, dy: amount))
        }

        @usableFromInline
        nonisolated var layoutDirectionBehavior: LayoutDirectionBehavior { .fixed }

        @usableFromInline
        var animatableData: CGFloat {
            get { amount }
            set { amount = newValue }
        }

        @usableFromInline
        nonisolated func inset(by amount: CGFloat) -> Self {
            Self(amount: self.amount + amount)
        }
    }
}

@available(OpenSwiftUI_v5_0, *)
extension Shape where Self == ButtonBorderShape {
    public static var buttonBorder: ButtonBorderShape { .automatic }
}

@available(OpenSwiftUI_v3_0, *)
private struct ButtonBorderShapeKey: EnvironmentKey {
    static var defaultValue: ButtonBorderShape { .automatic }
}

@available(OpenSwiftUI_v3_0, *)
extension EnvironmentValues {
    @usableFromInline
    var _buttonBorderShape: ButtonBorderShape {
        get { self[ButtonBorderShapeKey.self] }
        set { self[ButtonBorderShapeKey.self] = newValue }
    }
}

@available(OpenSwiftUI_v3_0, *)
extension View {
    @inlinable
    nonisolated public func buttonBorderShape(_ shape: ButtonBorderShape) -> some View {
        environment(\._buttonBorderShape, shape)
    }
}
