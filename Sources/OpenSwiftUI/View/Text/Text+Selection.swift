//
//  Text+Selection.swift
//  OpenSwiftUI
//
//  Audited for 6.5.4
//  Status: Complete

public import OpenSwiftUICore

// MARK: - View + textSelection

@available(OpenSwiftUI_v3_0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension View {
    /// Controls whether people can select text within this view.
    nonisolated public func textSelection<S>(_ selectability: S) -> some View where S: TextSelectability {
        modifier(TextSelectabilityModifier<S>())
    }
}

// MARK: - TextSelectabilityModifier [TBA]

struct TextSelectabilityModifier<S>: PrimitiveViewModifier, _GraphInputsModifier where S: TextSelectability {
    nonisolated init() {
        _openSwiftUIEmptyStub()
    }

    static func _makeInputs(modifier: _GraphValue<Self>, inputs: inout _GraphInputs) {
        inputs[TextAllowsSelection.self] = S.allowsSelection
        #if os(macOS)
        inputs[ExplicitTextSelectionInput.self] = true
        #endif
        #if os(iOS) || os(visionOS)
        inputs.textSelectionRepresentation = UIKitTextSelectionRepresentation.self
        #elseif os(macOS)
        inputs.textSelectionRepresentation = AppKitTextSelectionRepresentation.self
        #endif
    }
}

#if os(macOS)
// MARK: - selectableTextByDefault [Darling]

// Whether a textSelection(_:) modifier has decided for the text below it.
private struct ExplicitTextSelectionInput: ViewInput {
    static let defaultValue = false
}

@available(OpenSwiftUI_v3_0, *)
extension View {
    /// Makes the text below selectable unless a `textSelection(_:)` modifier decided otherwise.
    nonisolated func selectableTextByDefault() -> some View {
        modifier(DefaultTextSelectionModifier())
    }
}

private struct DefaultTextSelectionModifier: PrimitiveViewModifier, _GraphInputsModifier {
    nonisolated init() {}

    static func _makeInputs(modifier: _GraphValue<Self>, inputs: inout _GraphInputs) {
        if !inputs[ExplicitTextSelectionInput.self] {
            inputs[TextAllowsSelection.self] = true
            inputs.textSelectionRepresentation = AppKitTextSelectionRepresentation.self
        }
    }
}
#endif
