import SwiftUI
import FocusLoopCore

enum FocusTheme {
    static let background = Color(red: 0.043, green: 0.055, blue: 0.078)
    static let surface = Color(red: 0.078, green: 0.098, blue: 0.137)
    static let surfaceElevated = Color(red: 0.106, green: 0.133, blue: 0.184)
    static let border = Color.white.opacity(0.09)
    static let textPrimary = Color(red: 0.949, green: 0.961, blue: 0.980)
    static let textMuted = Color(red: 0.569, green: 0.620, blue: 0.706)

    static let focusAccent = Color(red: 0.0, green: 0.898, blue: 1.0)     // #00E5FF
    static let shortBreakAccent = Color(red: 0.063, green: 0.725, blue: 0.506) // #10B981
    static let longBreakAccent = Color(red: 0.961, green: 0.620, blue: 0.043)  // #F59E0B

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

