import SwiftUI
import AppKit

@main
struct ClaudeLightApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var peakService = PeakHoursService()

    var body: some Scene {
        MenuBarExtra {
            StatusView(service: peakService)
        } label: {
            // FIX 3: Use Image directly with SF Symbol for reliable reactivity.
            // @StateObject + @Published triggers re-evaluation of body,
            // which re-evaluates this label closure since it reads peakService.isPeak.
            Image(nsImage: Self.makeStatusIcon(isPeak: peakService.isPeak))
        }
        .menuBarExtraStyle(.window)
    }

    // Claude-style sparkle icon colored green (off-peak) or red (peak)
    private static func makeStatusIcon(isPeak: Bool) -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let image = NSImage(size: size, flipped: false) { rect in
            let color: NSColor = isPeak ? .systemRed : .systemGreen
            color.setFill()
            color.setStroke()

            let cx = rect.midX
            let cy = rect.midY

            // Draw a Claude-style sparkle/asterisk: 4 "petals" radiating from center
            // Each petal is an elongated oval, rotated 45° apart
            let petalLength: CGFloat = 7.0
            let petalWidth: CGFloat = 2.8

            let context = NSGraphicsContext.current!.cgContext
            context.saveGState()
            context.translateBy(x: cx, y: cy)

            // Draw 4 petals at 0°, 45°, 90°, 135° (creates 8-point sparkle)
            for i in 0..<4 {
                context.saveGState()
                let angle = CGFloat(i) * .pi / 4.0
                context.rotate(by: angle)

                // Each petal: elongated oval centered at origin, extending up and down
                let petalRect = CGRect(
                    x: -petalWidth / 2,
                    y: -petalLength,
                    width: petalWidth,
                    height: petalLength * 2
                )
                let petalPath = CGPath(ellipseIn: petalRect, transform: nil)
                context.addPath(petalPath)
                context.fillPath()

                context.restoreGState()
            }

            // Small center circle for solidity
            let centerSize: CGFloat = 3.0
            let centerRect = CGRect(
                x: -centerSize / 2,
                y: -centerSize / 2,
                width: centerSize,
                height: centerSize
            )
            context.addEllipse(in: centerRect)
            context.fillPath()

            context.restoreGState()
            return true
        }
        image.isTemplate = false
        return image
    }
}
