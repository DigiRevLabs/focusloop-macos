import SwiftUI
import FocusLoopCore

@main
struct FocusLoopApp: App {
    @State private var engine: FocusTimerEngine
    @State private var launchAtLogin = LaunchAtLoginManager()

    init() {
        let timerEngine = FocusTimerEngine()
        timerEngine.onPhaseCompleted = { finishedPhase in
            if timerEngine.soundEnabled {
                SoundFeedback.playCompletion(for: finishedPhase)
            }
        }
        _engine = State(initialValue: timerEngine)
    }

    var body: some Scene {
        MenuBarExtra {
            PopoverContentView(engine: engine, launchAtLogin: launchAtLogin)
        } label: {
            MenuBarLabel(engine: engine)
        }
        .menuBarExtraStyle(.window)
    }
}

