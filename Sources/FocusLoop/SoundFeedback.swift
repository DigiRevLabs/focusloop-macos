import AppKit
import FocusLoopCore

@MainActor
enum SoundFeedback {
    static func playCompletion(for finishedPhase: TimerPhase) {
        let soundName: NSSound.Name = finishedPhase == .focus ? "Glass" : "Pop"
        if let sound = NSSound(named: soundName) {
            sound.volume = 0.65
            sound.play()
        } else {
            NSSound.beep()
        }
    }
}

