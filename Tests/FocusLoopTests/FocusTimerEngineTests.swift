import Foundation
import Testing
@testable import FocusLoopCore

@MainActor
struct FocusTimerEngineTests {
    private func makeDefaults() -> UserDefaults {
        let suiteName = "com.digirevlabs.focusloop.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }

    @Test func startsInClassicIdleState() {
        let engine = FocusTimerEngine(defaults: makeDefaults())
        #expect(engine.phase == .focus)
        #expect(engine.status == .idle)
        #expect(engine.selectedPreset == .classic)
        #expect(engine.formattedTime == "25:00")
        #expect(engine.todayLoops == 0)
    }

    @Test func pausePreservesRemainingTime() {
        var now = Date(timeIntervalSince1970: 1_700_000_000)
        let engine = FocusTimerEngine(defaults: makeDefaults(), clock: { now })

        engine.start()
        #expect(engine.status == .running)

        now = now.addingTimeInterval(65)
        engine.pause()

        #expect(engine.status == .paused)
        #expect(Int(engine.remainingSeconds) == 25 * 60 - 65)
        #expect(engine.formattedTime == "23:55")
    }

    @Test func fourFocusLoopsTriggerLongBreak() {
        var now = Date(timeIntervalSince1970: 1_700_000_000)
        let engine = FocusTimerEngine(defaults: makeDefaults(), clock: { now })

        for loop in 1...4 {
            #expect(engine.phase == .focus)
            engine.start()
            now = now.addingTimeInterval(25 * 60 + 1)
            engine.tick()

            #expect(engine.todayLoops == loop)

            if loop < 4 {
                #expect(engine.phase == .shortBreak)
                engine.skipPhase()
            } else {
                #expect(engine.phase == .longBreak)
            }
        }

        // Finishing long break resets cycle back to focus
        engine.skipPhase()
        #expect(engine.phase == .focus)
        #expect(engine.completedFocusInCycle == 0)
    }

    @Test func switchingPresetResetsToFocus() {
        let engine = FocusTimerEngine(defaults: makeDefaults())
        engine.selectPreset(.deepWork)

        #expect(engine.selectedPreset == .deepWork)
        #expect(engine.phase == .focus)
        #expect(engine.status == .idle)
        #expect(engine.formattedTime == "50:00")
    }
}

