import SwiftUI
import FocusLoopCore

struct MenuBarLabel: View {
    let engine: FocusTimerEngine

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: iconName)
                .symbolRenderingMode(.hierarchical)

            if engine.status != .idle {
                Text(engine.formattedTime)
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .monospacedDigit()
            }
        }
        .accessibilityLabel("FocusLoop \(engine.phase.title) \(engine.formattedTime)")
    }

    private var iconName: String {
        switch engine.status {
        case .idle:
            return "circle.dashed"
        case .running:
            return engine.phase == .focus ? "circle.inset.filled" : "leaf.fill"
        case .paused:
            return "pause.circle"
        }
    }
}

