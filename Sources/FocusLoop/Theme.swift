import SwiftUI
import FocusLoopCore

enum FocusTheme {
    static let background = Color(red: 0.035, green: 0.035, blue: 0.043)       // #09090B
    static let surface = Color(red: 0.067, green: 0.067, blue: 0.078)          // #111114
    static let surfaceElevated = Color(red: 0.094, green: 0.094, blue: 0.110)  // #18181C
    static let border = Color.white.opacity(0.08)
    static let textPrimary = Color(red: 0.980, green: 0.980, blue: 0.980)      // #FAFAFA
    static let textMuted = Color(red: 0.631, green: 0.631, blue: 0.667)        // #A1A1AA

    static let focusAccent = Color(red: 0.133, green: 0.827, blue: 0.933)      // #22D3EE
    static let shortBreakAccent = Color(red: 0.204, green: 0.827, blue: 0.600) // #34D399
    static let longBreakAccent = Color(red: 0.898, green: 0.643, blue: 0.263)  // #E5A443

    static func accent(for phase: TimerPhase) -> Color {
        switch phase {
        case .focus:
            return focusAccent
        case .shortBreak:
            return shortBreakAccent
        case .longBreak:
            return longBreakAccent
        }
    }
}

