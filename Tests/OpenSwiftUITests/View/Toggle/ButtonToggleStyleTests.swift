// Copyright (C) 2026 Lubos Dolezel

@testable import OpenSwiftUI
@_spi(ForOpenSwiftUIOnly) import OpenSwiftUICore
import Testing

@MainActor
struct ButtonToggleStyleTests {
    private final class Model {
        var state: ToggleState
        init(_ state: ToggleState) { self.state = state }

        var configuration: ToggleStyleConfiguration {
            let binding = Binding(get: { self.state }, set: { self.state = $0 })
            return ToggleStyleConfiguration(
                label: .init(),
                isOn: binding.projecting(ToggleStateBool()),
                toggleState: binding,
                isMixed: state == .mixed,
                effect: .binding
            )
        }
    }

    private func button(_ model: Model) throws -> BorderedButtonSurface<ToggleStyleConfiguration.Label> {
        let body: Any = ButtonToggleStyle.button.makeBody(configuration: model.configuration)
        return try #require(body as? BorderedButtonSurface<ToggleStyleConfiguration.Label>)
    }

    @Test
    func theButtonIsFilledOnlyWhileTheToggleIsOn() throws {
        #expect(try !button(Model(.off)).prominent)
        #expect(try button(Model(.on)).prominent)
        #expect(try !button(Model(.mixed)).prominent)
    }

    @Test
    func pressingTheButtonChangesTheToggle() throws {
        let model = Model(.off)
        try button(model).action()
        #expect(model.state == .on)
        try button(model).action()
        #expect(model.state == .off)
    }
}
