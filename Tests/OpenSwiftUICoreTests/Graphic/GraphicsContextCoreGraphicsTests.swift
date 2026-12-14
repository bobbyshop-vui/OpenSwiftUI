// Copyright (C) 2026 Lubos Dolezel

#if canImport(CoreGraphics)
import CoreGraphics
import OpenSwiftUICore
import Testing

struct GraphicsContextCoreGraphicsTests {
    private enum DrawingError: Error, Equatable {
        case interrupted
    }

    @Test
    func usesTheBackingContextAndRestoresDrawingState() throws {
        let bitmap = try #require(CGContext(
            data: nil, width: 4, height: 1, bitsPerComponent: 8, bytesPerRow: 16,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
        ))
        let originalTransform = bitmap.ctm
        bitmap.clear(CGRect(x: 0, y: 0, width: 4, height: 1))

        GraphicsContext.renderingTo(cgContext: bitmap, environment: .init(), deviceScale: nil) { context in
            var translated = context
            translated.translateBy(x: 2, y: 0)
            translated.withCGContext { proxy in
                proxy.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
                proxy.fill(CGRect(x: 0, y: 0, width: 1, height: 1))
            }

            #expect(throws: DrawingError.interrupted) {
                try context.withCGContext { proxy in
                    proxy.translateBy(x: 3, y: 0)
                    throw DrawingError.interrupted
                }
            }

            context.withCGContext { proxy in
                proxy.setFillColor(red: 0, green: 1, blue: 0, alpha: 1)
                proxy.fill(CGRect(x: 0, y: 0, width: 1, height: 1))
            }
        }

        #expect(bitmap.ctm == originalTransform)
        let pixels = try #require(bitmap.data).assumingMemoryBound(to: UInt8.self)
        #expect(Array(UnsafeBufferPointer(start: pixels, count: 16)) ==
            [0, 255, 0, 255, 0, 0, 0, 0, 255, 0, 0, 255, 0, 0, 0, 0])
    }
}
#endif
