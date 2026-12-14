// Copyright (C) 2026 Lubos Dolezel

public import OpenSwiftUICore

/// A type that specifies the appearance and interaction of pickers.
@available(OpenSwiftUI_v1_0, *)
public protocol PickerStyle {
    static func _makeView<SelectionValue: Hashable>(
        value: _GraphValue<_PickerValue<Self, SelectionValue>>, inputs: _ViewInputs
    ) -> _ViewOutputs

    static func _makeViewList<SelectionValue: Hashable>(
        value: _GraphValue<_PickerValue<Self, SelectionValue>>, inputs: _ViewListInputs
    ) -> _ViewListOutputs
}

@available(OpenSwiftUI_v1_0, *)
public struct _PickerValue<Style: PickerStyle, SelectionValue: Hashable> {
    fileprivate var style: Style
    fileprivate var selection: Binding<SelectionValue>
    fileprivate var label: AnyView
    fileprivate var children: _VariadicView.Children
}

@available(OpenSwiftUI_v1_0, *)
private struct StyledPicker<Style: PickerStyle, Selection: Hashable> {
    var value: _PickerValue<Style, Selection>
}

@available(OpenSwiftUI_v1_0, *)
extension StyledPicker: PrimitiveView {
    nonisolated static func _makeView(view: _GraphValue<Self>, inputs: _ViewInputs) -> _ViewOutputs {
        Style._makeView(value: view[\.value], inputs: inputs)
    }

    nonisolated static func _makeViewList(view: _GraphValue<Self>, inputs: _ViewListInputs) -> _ViewListOutputs {
        Style._makeViewList(value: view[\.value], inputs: inputs)
    }
}

@available(OpenSwiftUI_v1_0, *)
extension PickerStyle {
    @MainActor
    func makePicker<Selection: Hashable>(
        selection: Binding<Selection>, label: AnyView, children: _VariadicView.Children
    ) -> AnyView {
        AnyView(StyledPicker(value: _PickerValue(style: self, selection: selection, label: label, children: children)))
    }
}

@available(OpenSwiftUI_v1_0, *)
private struct PickerStyleKey: EnvironmentKey {
    static var defaultValue: any PickerStyle { MenuPickerStyle() }
}

@available(OpenSwiftUI_v1_0, *)
extension EnvironmentValues {
    var pickerStyle: any PickerStyle {
        get { self[PickerStyleKey.self] }
        set { self[PickerStyleKey.self] = newValue }
    }
}

@available(OpenSwiftUI_v1_0, *)
extension View {
    nonisolated public func pickerStyle<S: PickerStyle>(_ style: S) -> some View {
        environment(\.pickerStyle, style)
    }
}

/// A picker style that presents the options in a menu.
@available(OpenSwiftUI_v1_0, *)
public struct MenuPickerStyle: PickerStyle {
    public init() {}

    public static func _makeView<SelectionValue: Hashable>(
        value: _GraphValue<_PickerValue<Self, SelectionValue>>, inputs: _ViewInputs
    ) -> _ViewOutputs {
        MenuPicker<SelectionValue>._makeView(view: value[\.menu], inputs: inputs)
    }

    public static func _makeViewList<SelectionValue: Hashable>(
        value: _GraphValue<_PickerValue<Self, SelectionValue>>, inputs: _ViewListInputs
    ) -> _ViewListOutputs {
        MenuPicker<SelectionValue>._makeViewList(view: value[\.menu], inputs: inputs)
    }
}

@available(OpenSwiftUI_v1_0, *)
extension PickerStyle where Self == MenuPickerStyle {
    public static var menu: MenuPickerStyle { .init() }
}

@available(OpenSwiftUI_v1_0, *)
extension _PickerValue where Style == MenuPickerStyle {
    fileprivate var menu: MenuPicker<SelectionValue> {
        MenuPicker(selection: selection, label: label, children: children)
    }
}

@available(OpenSwiftUI_v1_0, *)
private struct MenuPicker<Selection: Hashable> {
    @State private var isPresented = false
    @Environment(\.isEnabled) private var isEnabled
    var selection: Binding<Selection>
    var label: AnyView
    var children: _VariadicView.Children

    nonisolated init(selection: Binding<Selection>, label: AnyView, children: _VariadicView.Children) {
        self.selection = selection
        self.label = label
        self.children = children
    }

    private struct Option: Identifiable {
        var id: AnyHashable { view.id }
        var view: _VariadicView.Children.Element
        var value: Selection
    }

    private var options: [Option] {
        children.compactMap { child in
            switch child[TagValueTraitKey<Selection>.self] {
            case let .tagged(value):
                Option(view: child, value: value)
            case .untagged:
                child.id(as: Selection.self).map { Option(view: child, value: $0) }
            }
        }
    }
}

@available(OpenSwiftUI_v1_0, *)
extension MenuPicker: View {
    var body: some View {
        let options = options
        Button {
            isPresented.toggle()
        } label: {
            HStack {
                label
                if let selected = options.first(where: { $0.value == selection.wrappedValue }) {
                    selected.view
                }
                Image(systemName: "chevron.down")
            }
        }
        .disabled(options.isEmpty)
        .overlay(alignment: .topLeading) {
            if isEnabled && isPresented && !options.isEmpty {
                GeometryReader { anchor in
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(options) { option in
                            Button {
                                selection.wrappedValue = option.value
                                isPresented = false
                            } label: {
                                HStack {
                                    Image(systemName: "checkmark")
                                        .opacity(option.value == selection.wrappedValue ? 1 : 0)
                                    option.view
                                }
                            }
                        }
                    }
                    .padding(4)
                    .fixedSize()
                    .background(.background)
                    .offset(y: anchor.size.height)
                }
            }
        }
        .zIndex(isPresented ? 1 : 0)
    }
}
