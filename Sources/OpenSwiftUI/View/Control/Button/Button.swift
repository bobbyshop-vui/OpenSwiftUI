//
//  ButtonRole.swift
//  OpenSwiftUI
//
//  Audited for 3.5.2
//  Status: Empty

public struct Button<Label>: View where Label: View {
    private let action: () -> Void
    private let label: Label
    @Environment(\.borderedButtonProminence) private var borderedProminence

    public init(action: @escaping () -> Void, @ViewBuilder label: () -> Label) {
        self.action = action
        self.label = label()
    }

    public var body: some View {
        if #available(OpenSwiftUI_v3_0, *), let borderedProminence {
            BorderedButtonSurface(label: label, action: action, prominent: borderedProminence)
        } else {
            label.onTapGesture(perform: action)
        }
    }
}
