// Copyright (C) 2026 Lubos Dolezel

import OpenSwiftUICore

#if os(macOS)
import AppKit
import Dispatch
#endif

struct FocusRequest {
    let location: ObjectIdentifier
    let value: AnyHashable
    let requested: Bool
    let matches: () -> Bool
    let update: (Bool) -> Void

    func hasSameTarget(as other: FocusRequest?) -> Bool {
        guard let other else { return false }
        return location == other.location && value == other.value
    }
}

private struct FocusRequestKey: EnvironmentKey {
    static var defaultValue: FocusRequest? { nil }
}

extension EnvironmentValues {
    var focusRequest: FocusRequest? {
        get { self[FocusRequestKey.self] }
        set { self[FocusRequestKey.self] = newValue }
    }
}

@available(OpenSwiftUI_v1_0, *)
extension View {
    /// Controls whether this view can accept keyboard focus.
    nonisolated public func focusable(_ isFocusable: Bool = true) -> some View {
        #if os(macOS)
        modifier(FocusableModifier(isFocusable: isFocusable))
        #else
        self
        #endif
    }
}

@available(OpenSwiftUI_v3_0, *)
extension View {
    /// Reads and sets this view's focus through a Boolean binding.
    nonisolated public func focused(_ binding: FocusState<Bool>.Binding) -> some View {
        environment(\.focusRequest, binding.focusRequest(matching: true))
    }

    /// Associates this view with a value in a shared focus state.
    nonisolated public func focused<Value: Hashable>(
        _ binding: FocusState<Value>.Binding,
        equals value: Value
    ) -> some View {
        environment(\.focusRequest, binding.focusRequest(matching: value))
    }
}

#if os(macOS)
@available(OpenSwiftUI_v1_0, *)
private struct FocusableModifier: ViewModifier {
    @Environment(\.focusRequest) private var request
    @Environment(\.isEnabled) private var isEnabled
    var isFocusable: Bool

    func body(content: Content) -> some View {
        content.background(
            FocusResponder(isFocusable: isFocusable && isEnabled, request: request)
        )
    }
}

@available(OpenSwiftUI_v1_0, *)
private struct FocusResponder: NSViewRepresentable {
    var isFocusable: Bool
    var request: FocusRequest?

    func makeNSView(context: Context) -> ResponderView {
        ResponderView()
    }

    func updateNSView(_ view: ResponderView, context: Context) {
        view.configure(isFocusable: isFocusable, request: request)
    }

    static func dismantleNSView(_ view: ResponderView, coordinator: ()) {
        view.configure(isFocusable: false, request: nil)
    }

    final class ResponderView: NSView {
        private var isFocusable = false
        private var request: FocusRequest?

        override var acceptsFirstResponder: Bool { isFocusable }

        override func hitTest(_ point: NSPoint) -> NSView? { nil }

        override var focusRingMaskBounds: NSRect { bounds }

        override func drawFocusRingMask() {
            NSBezierPath(rect: bounds).fill()
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            window?.recalculateKeyViewLoop()
            scheduleFocusUpdate()
        }

        override func becomeFirstResponder() -> Bool {
            guard isFocusable, super.becomeFirstResponder() else { return false }
            reportFocus(true)
            return true
        }

        override func resignFirstResponder() -> Bool {
            guard super.resignFirstResponder() else { return false }
            reportFocus(false)
            return true
        }

        func configure(isFocusable: Bool, request: FocusRequest?) {
            let focusabilityChanged = self.isFocusable != isFocusable
            let previous = self.request
            self.isFocusable = isFocusable
            self.request = request
            if window?.firstResponder === self,
               let previous, !previous.hasSameTarget(as: request) {
                DispatchQueue.main.async { previous.update(false) }
            }
            if focusabilityChanged {
                window?.recalculateKeyViewLoop()
            }
            scheduleFocusUpdate()
        }

        private func scheduleFocusUpdate() {
            // Moving first responder can update a focus binding. Let the graph
            // finish its update before making the AppKit call.
            DispatchQueue.main.async { [weak self] in
                guard let self, let window = self.window else { return }
                let focused = window.firstResponder === self
                if self.isFocusable, let request = self.request, request.requested, request.matches() {
                    if !focused {
                        window.makeFirstResponder(self)
                    }
                } else if focused, !self.isFocusable || self.request != nil {
                    window.makeFirstResponder(nil)
                }
            }
        }

        private func reportFocus(_ focused: Bool) {
            DispatchQueue.main.async { [weak self] in
                guard let self, (self.window?.firstResponder === self) == focused else { return }
                self.request?.update(focused)
                self.setKeyboardFocusRingNeedsDisplay(self.bounds)
            }
        }
    }
}
#endif
