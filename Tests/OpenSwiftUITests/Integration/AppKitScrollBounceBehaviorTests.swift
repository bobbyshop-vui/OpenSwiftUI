// Copyright (C) 2026 Lubos Dolezel

#if os(macOS)
import AppKit
import OpenSwiftUI
import Testing

@MainActor
private func scrollView(in parent: NSView) -> NSScrollView? {
    parent as? NSScrollView ?? parent.subviews.lazy.compactMap { scrollView(in: $0) }.first
}

/// The horizontal and vertical elasticity of the scroll view in `content`, shown at 140 by 110.
@MainActor
private func elasticity<Content: View>(_ content: Content) throws -> [NSScrollView.Elasticity] {
    let frame = CGRect(x: 0, y: 0, width: 140, height: 110)
    let window = NSWindow(contentRect: frame, styleMask: [.borderless], backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    let host = NSHostingView(rootView: content.frame(width: 140, height: 110))
    host.frame = frame
    window.contentView = host
    defer { window.close() }
    host.layoutSubtreeIfNeeded()
    let scroll = try #require(scrollView(in: host))
    scroll.layoutSubtreeIfNeeded()
    return [scroll.horizontalScrollElasticity, scroll.verticalScrollElasticity]
}

@MainActor
struct AppKitScrollBounceBehaviorTests {
    private func scroll(height: CGFloat) -> some View {
        ScrollView { Color.red.frame(width: 50, height: height) }
    }

    @Test
    @available(macOS 13.3, *)
    func systemBehaviorIsTheDefault() throws {
        #expect(try elasticity(scroll(height: 20)) == [.automatic, .automatic])
        let reset = scroll(height: 20).scrollBounceBehavior(.automatic).scrollBounceBehavior(.always)
        #expect(try elasticity(reset) == [.automatic, .automatic])
    }

    @Test
    @available(macOS 13.3, *)
    func basedOnSizeStopsBouncingWhenTheContentFits() throws {
        #expect(try elasticity(scroll(height: 20).scrollBounceBehavior(.basedOnSize)) == [.automatic, .none])
        #expect(try elasticity(scroll(height: 110).scrollBounceBehavior(.basedOnSize)) == [.automatic, .none])
        #expect(try elasticity(scroll(height: 300).scrollBounceBehavior(.basedOnSize)) == [.automatic, .automatic])
    }

    @Test
    @available(macOS 13.3, *)
    func axesAreSetOneByOne() throws {
        let both = scroll(height: 20)
            .scrollBounceBehavior(.always, axes: .horizontal)
            .scrollBounceBehavior(.basedOnSize, axes: [.horizontal, .vertical])
        #expect(try elasticity(both) == [.allowed, .none])
    }
}
#endif
