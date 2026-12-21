// Copyright (C) 2026 Lubos Dolezel

#if os(macOS)
import AppKit
import OpenSwiftUI
import Testing

@MainActor
private final class MarkerView: NSView {
    var id = 0
}

private struct Marker: NSViewRepresentable {
    let id: Int

    func makeNSView(context: Context) -> MarkerView {
        let view = MarkerView(frame: .zero)
        view.id = id
        return view
    }

    func updateNSView(_ view: MarkerView, context: Context) {
        view.id = id
    }
}

private struct Branching<Content: View>: View {
    let first: Bool
    let content: Content

    var body: some View {
        if first {
            content
        } else {
            content.padding(3)
        }
    }
}

@MainActor
private func markers(in view: NSView) -> [MarkerView] {
    ((view as? MarkerView).map { [$0] } ?? []) + view.subviews.flatMap { markers(in: $0) }
}

@MainActor
private func switchBranch<Content: View>(_ content: (Int) -> Content) throws {
    let frame = CGRect(x: 0, y: 0, width: 200, height: 160)
    let host = NSHostingView(rootView: Branching(first: true, content: content(1)))
    host.frame = frame
    let window = NSWindow(contentRect: frame, styleMask: [.borderless], backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    window.contentView = host
    defer { window.close() }

    func settle(until condition: () -> Bool) {
        let end = Date().addingTimeInterval(3)
        while !condition() && Date() < end {
            host.layoutSubtreeIfNeeded()
            RunLoop.current.run(until: Date().addingTimeInterval(0.02))
        }
    }

    settle { markers(in: host).map(\.id) == [1] }
    #expect(markers(in: host).map(\.id) == [1])

    host.rootView = Branching(first: false, content: content(2))
    settle { markers(in: host).map(\.id) == [2] }
    // The outgoing branch's native view is removed and the incoming one is shown.
    #expect(markers(in: host).map(\.id) == [2])

    host.rootView = Branching(first: true, content: content(3))
    settle { markers(in: host).map(\.id) == [3] }
    #expect(markers(in: host).map(\.id) == [3])
}

@Test
@MainActor
func switchingAConditionalBranchReplacesPlainNativeContent() throws {
    try switchBranch { Marker(id: $0).frame(width: 20, height: 20) }
}

@Test
@MainActor
func switchingAConditionalBranchReplacesScrollViewContent() throws {
    try switchBranch { id in ScrollView(.vertical) { Marker(id: id).frame(width: 20, height: 20) } }
}
#endif
