//
//  AppKitAccessibilityModifierTests.swift
//  OpenSwiftUITests

#if os(macOS)
import AppKit
import OpenSwiftUI
import OpenSwiftUITestsSupport
import Testing

@MainActor
private func accessibilityElements<Content: View>(_ content: Content) -> [NSAccessibilityElement] {
    let frame = CGRect(x: 0, y: 0, width: 200, height: 100)
    let window = NSWindow(contentRect: frame, styleMask: [.borderless], backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    let host = NSHostingView(rootView: content)
    host.frame = frame
    window.contentView = host
    defer { window.close() }
    host.layoutSubtreeIfNeeded()
    return (host.accessibilityChildren() ?? []).compactMap { $0 as? NSAccessibilityElement }
}

@MainActor
private func onlyElement<Content: View>(_ content: Content) throws -> NSAccessibilityElement {
    let elements = accessibilityElements(content)
    #expect(elements.count == 1)
    return try #require(elements.first)
}

private func children(of element: NSAccessibilityElement) -> [NSAccessibilityElement] {
    (element.accessibilityChildren() ?? []).compactMap { $0 as? NSAccessibilityElement }
}

@MainActor
@Suite(.tags(.aigc))
struct AppKitAccessibilityModifierTests {
    private var box: some View {
        Color.red.frame(width: 40, height: 20)
    }

    @Test
    func labelValueAndHintReachOneElement() throws {
        let label = String("Volume")
        let element = try onlyElement(
            box.accessibilityLabel(label)
                .accessibilityValue("Half")
                .accessibilityHint(Text(verbatim: "Adjusts loudness"))
                .accessibilityIdentifier("volume")
        )
        #expect(element.accessibilityLabel() == "Volume")
        #expect(element.accessibilityValue() as? String == "Half")
        #expect(element.accessibilityHelp() == "Adjusts loudness")
        #expect(element.accessibilityIdentifier() == "volume")
        #expect(children(of: element).isEmpty)
    }

    @Test
    func aSecondAttachmentOfTheSameViewDescribesTheSameElement() throws {
        let element = try onlyElement(
            box.accessibilityLabel("Play").accessibilityValue(Text(verbatim: "On"))
        )
        #expect(element.accessibilityLabel() == "Play")
        #expect(element.accessibilityValue() as? String == "On")
        #expect(children(of: element).isEmpty)
    }

    @Test
    func aContainerKeepsItsOwnElement() throws {
        let element = try onlyElement(
            VStack {
                box.accessibilityLabel("Child")
                box
            }
            .accessibilityLabel("Group")
        )
        #expect(element.accessibilityLabel() == "Group")
        #expect(children(of: element).map { $0.accessibilityLabel() } == ["Child"])
    }

    @Test
    func hidingAnAttachmentRemovesItsElement() {
        #expect(accessibilityElements(box.accessibilityLabel("Box").accessibilityHidden(true)).isEmpty)
    }

    @Test
    func aHiddenChildDoesNotHideItsStack() throws {
        let element = try onlyElement(
            VStack {
                box.accessibilityLabel("Child").accessibilityHidden(true)
            }
            .accessibilityLabel("Group")
        )
        #expect(element.accessibilityLabel() == "Group")
        #expect(children(of: element).isEmpty)
    }

    @Test
    func twoIdentifiersKeepTwoElements() throws {
        let element = try onlyElement(
            VStack {
                box.accessibilityIdentifier("inner")
            }
            .accessibilityIdentifier("outer")
        )
        #expect(element.accessibilityIdentifier() == "outer")
        #expect(children(of: element).map { $0.accessibilityIdentifier() } == ["inner"])
    }
}
#endif
