// Copyright (C) 2026 Lubos Dolezel

#if os(macOS)
import AppKit
import OpenSwiftUI
import OpenSwiftUICore
import Testing

@MainActor
struct LabelStyleTests {
    private struct Both: LabelStyle {
        func makeBody(configuration: Configuration) -> some View {
            HStack(spacing: 0) {
                configuration.icon
                configuration.title
            }
        }
    }

    private struct Forwarding: LabelStyle {
        func makeBody(configuration: Configuration) -> some View {
            Label(configuration)
                .padding(.horizontal, 3)
        }
    }

    @Test
    func stylesChooseContentAndCanForwardToTheOuterStyle() {
        _ = NSApplication.shared
        let label = Label {
            Color.red.frame(width: 30, height: 16)
        } icon: {
            Color.blue.frame(width: 10, height: 20)
        }

        #expect(size(of: label.labelStyle(.titleOnly)) == CGSize(width: 30, height: 16))
        #expect(size(of: label.labelStyle(.iconOnly)) == CGSize(width: 10, height: 20))
        #expect(size(of: label.labelStyle(Both())) == CGSize(width: 40, height: 20))
        #expect(size(of: label.labelStyle(Forwarding()).labelStyle(.iconOnly)) == CGSize(width: 16, height: 20))
    }

    private func size<Content: View>(of view: Content) -> CGSize {
        NSHostingController(rootView: view).sizeThatFits(in: CGSize(width: 100, height: 100))
    }
}
#endif
