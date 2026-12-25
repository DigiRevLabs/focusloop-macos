import AppKit
import SwiftUI
import FocusLoopCore

@main
struct FocusLoopApp: App {
    @Environment(\.openWindow) private var openWindow
    @AppStorage("focusloop.hasSeenWelcome") private var hasSeenWelcome = false
    @State private var engine: FocusTimerEngine
    @State private var launchAtLogin = LaunchAtLoginManager()
    @State private var isFloating = false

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
        Window("FocusLoop", id: "main") {
            Group {
                if hasSeenWelcome {
                    PopoverContentView(
                        engine: engine,
                        launchAtLogin: launchAtLogin,
                        isWindowMode: true,
                        isFloating: $isFloating
                    )
                } else {
                    WelcomeView {
                        withAnimation(.snappy(duration: 0.25)) {
                            hasSeenWelcome = true
                        }
                    }
                }
            }
            .background(WindowConfigurator(isFloating: isFloating))
            .onAppear {
                NSApp.activate(ignoringOtherApps: true)
            }
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .defaultPosition(.center)

        MenuBarExtra {
            PopoverContentView(
                engine: engine,
                launchAtLogin: launchAtLogin,
                isWindowMode: false,
                onOpenMainWindow: {
                    NSApp.activate(ignoringOtherApps: true)
                    openWindow(id: "main")
                }
            )
        } label: {
            MenuBarLabel(engine: engine)
        }
        .menuBarExtraStyle(.window)
    }
}
