import Foundation

public enum TimerPhase: String, CaseIterable, Codable, Sendable {
    case focus
    case shortBreak
    case longBreak

    public var title: String {
        switch self {
        case .focus:
            return "Focus"
        case .shortBreak:
            return "Short Break"
        case .longBreak:
            return "Long Break"
        }
    }

    public var shortLabel: String {
        switch self {
        case .focus:
            return "FOCUS"
        case .shortBreak:
            return "BREAK"
        case .longBreak:
            return "REST"
        }
    }
}

public enum TimerStatus: Equatable, Sendable {
    case idle
    case running
    case paused
}

public struct TimerPreset: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let name: String
    public let focusMinutes: Int
    public let shortBreakMinutes: Int
    public let longBreakMinutes: Int

    public init(
        id: String,
        name: String,
        focusMinutes: Int,
        shortBreakMinutes: Int,
        longBreakMinutes: Int
    ) {
        self.id = id
        self.name = name
        self.focusMinutes = max(1, min(180, focusMinutes))
        self.shortBreakMinutes = max(1, min(60, shortBreakMinutes))
        self.longBreakMinutes = max(1, min(60, longBreakMinutes))
    }

    public func durationSeconds(for phase: TimerPhase) -> TimeInterval {
        switch phase {
        case .focus:
            return TimeInterval(focusMinutes * 60)
        case .shortBreak:
            return TimeInterval(shortBreakMinutes * 60)
        case .longBreak:
            return TimeInterval(longBreakMinutes * 60)
        }
    }

    public var summary: String {
        "\(focusMinutes)/\(shortBreakMinutes)"
    }

    public static let classic = TimerPreset(
        id: "classic",
        name: "Classic",
        focusMinutes: 25,
        shortBreakMinutes: 5,
        longBreakMinutes: 15
    )

    public static let deepWork = TimerPreset(
        id: "deep",
        name: "Deep",
        focusMinutes: 50,
        shortBreakMinutes: 10,
        longBreakMinutes: 20
    )

    public static let sprint = TimerPreset(
        id: "sprint",
        name: "Sprint",
        focusMinutes: 15,
        shortBreakMinutes: 3,
        longBreakMinutes: 10
    )

    public static let builtIn: [TimerPreset] = [
        .classic,
        .deepWork,
        .sprint
    ]
}

