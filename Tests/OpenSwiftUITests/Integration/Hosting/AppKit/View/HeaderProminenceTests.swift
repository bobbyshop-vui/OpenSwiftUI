// Copyright (C) 2026 Lubos Dolezel

#if os(macOS)
import AppKit
import OpenSwiftUI
import OpenSwiftUICore
import Testing

@MainActor
struct HeaderProminenceTests {
    private struct Header: View {
        @Environment(\.headerProminence) private var prominence

        var body: some View {
            Color.clear.frame(width: 20, height: prominence == .increased ? 30 : 10)
        }
    }

    @Test
    func modifierSetsHeaderProminenceInItsSubtree() {
        _ = NSApplication.shared
        #expect(size(of: Header()) == CGSize(width: 20, height: 10))
        #expect(size(of: Header().headerProminence(.increased)) == CGSize(width: 20, height: 30))
        #expect(size(of: Header().headerProminence(.standard).headerProminence(.increased)) ==
            CGSize(width: 20, height: 10))
    }

    private func size<Content: View>(of view: Content) -> CGSize {
        NSHostingController(rootView: view).sizeThatFits(in: CGSize(width: 100, height: 100))
    }
}
#endif
