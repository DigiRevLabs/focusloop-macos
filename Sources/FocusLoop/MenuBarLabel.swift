import AppKit
import SwiftUI
import FocusLoopCore

struct MenuBarLabel: View {
    @ObservedObject var engine: FocusTimerEngine

    var body: some View {
        HStack(spacing: 5) {
            Image(nsImage: Self.menuBarRingImage(progress: engine.progress, status: engine.status))
                .renderingMode(.template)

            if engine.status != .idle {
                Text(engine.formattedTime)
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .monospacedDigit()
            }
        }
        .accessibilityLabel("FocusLoop \(engine.phase.title) \(engine.formattedTime)")
    }

    private static func menuBarRingImage(progress: Double, status: TimerStatus) -> NSImage {
        let size = NSSize(width: 16, height: 16)
        let image = NSImage(size: size, flipped: false) { rect in
            let center = CGPoint(x: rect.midX, y: rect.midY)
            let radius: CGFloat = 5.8

            // Outer subtle ring
            let track = NSBezierPath()
            track.appendArc(withCenter: center, radius: radius, startAngle: 0, endAngle: 360)
            track.lineWidth = 1.6
            NSColor.labelColor.withAlphaComponent(status == .idle ? 0.85 : 0.30).setStroke()
            track.stroke()

            if status == .idle {
                // Crisp center dot when idle
                let dot = NSBezierPath(ovalIn: NSRect(x: center.x - 1.8, y: center.y - 1.8, width: 3.6, height: 3.6))
                NSColor.labelColor.setFill()
                dot.fill()
            } else {
                // Active progress arc from 12 o'clock clockwise
                let clamped = max(0.08, min(1.0, progress))
                let startAngle: CGFloat = 90
                let endAngle: CGFloat = 90 - CGFloat(clamped) * 360
                let arc = NSBezierPath()
                arc.appendArc(withCenter: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: true)
                arc.lineWidth = 2.0
                arc.lineCapStyle = .round
                NSColor.labelColor.setStroke()
                arc.stroke()

                if status == .paused {
                    let bar1 = NSBezierPath(rect: NSRect(x: center.x - 2.1, y: center.y - 2.3, width: 1.4, height: 4.6))
                    let bar2 = NSBezierPath(rect: NSRect(x: center.x + 0.7, y: center.y - 2.3, width: 1.4, height: 4.6))
                    NSColor.labelColor.setFill()
                    bar1.fill()
                    bar2.fill()
                }
            }
            return true
        }
        image.isTemplate = true
        return image
    }
}
