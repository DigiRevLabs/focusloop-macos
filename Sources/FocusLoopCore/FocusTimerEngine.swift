import Combine
import Foundation

@MainActor
public final class FocusTimerEngine: ObservableObject {
    public static let loopsPerCycle = 4

    @Published public private(set) var phase: TimerPhase = .focus
    @Published public private(set) var status: TimerStatus = .idle
    @Published public private(set) var remainingSeconds: TimeInterval
    @Published public private(set) var completedFocusInCycle: Int = 0
    @Published public private(set) var todayLoops: Int = 0
    @Published public private(set) var selectedPreset: TimerPreset

    @Published public var customFocusMinutes: Int {
        didSet {
            let clamped = max(1, min(180, customFocusMinutes))
            if customFocusMinutes != clamped {
                customFocusMinutes = clamped
                return
            }
            defaults.set(clamped, forKey: Keys.customFocusMinutes)
            if selectedPreset.id == Keys.customPresetID {
                applyCustomPreset()
            }
        }
    }

    @Published public var customBreakMinutes: Int {
        didSet {
            let clamped = max(1, min(60, customBreakMinutes))
            if customBreakMinutes != clamped {
                customBreakMinutes = clamped
                return
            }
            defaults.set(clamped, forKey: Keys.customBreakMinutes)
            if selectedPreset.id == Keys.customPresetID {
                applyCustomPreset()
            }
        }
    }

    @Published public var soundEnabled: Bool {
        didSet { defaults.set(soundEnabled, forKey: Keys.soundEnabled) }
    }

    @Published public var autoStartNextPhase: Bool {
        didSet { defaults.set(autoStartNextPhase, forKey: Keys.autoStartNextPhase) }
    }

    public var onPhaseCompleted: ((TimerPhase) -> Void)?

    private let defaults: UserDefaults
    private let clock: () -> Date
    private var endDate: Date?
    private var tickerTask: Task<Void, Never>?

    private enum Keys {
        static let selectedPresetID = "focusloop.selectedPresetID"
        static let customFocusMinutes = "focusloop.customFocusMinutes"
        static let customBreakMinutes = "focusloop.customBreakMinutes"
        static let soundEnabled = "focusloop.soundEnabled"
        static let autoStartNextPhase = "focusloop.autoStartNextPhase"
        static let todayLoops = "focusloop.todayLoops"
        static let todayDateStamp = "focusloop.todayDateStamp"
        static let customPresetID = "custom"
    }

    public init(
        defaults: UserDefaults = .standard,
        clock: @escaping () -> Date = Date.init
    ) {
        self.defaults = defaults
        self.clock = clock

        let savedCustomFocus = defaults.object(forKey: Keys.customFocusMinutes) as? Int ?? 30
        let savedCustomBreak = defaults.object(forKey: Keys.customBreakMinutes) as? Int ?? 5
        let clampedCustomFocus = max(1, min(180, savedCustomFocus))
        let clampedCustomBreak = max(1, min(60, savedCustomBreak))
        self.customFocusMinutes = clampedCustomFocus
        self.customBreakMinutes = clampedCustomBreak

        self.soundEnabled = defaults.object(forKey: Keys.soundEnabled) as? Bool ?? true
        self.autoStartNextPhase = defaults.object(forKey: Keys.autoStartNextPhase) as? Bool ?? false

        let savedPresetID = defaults.string(forKey: Keys.selectedPresetID) ?? TimerPreset.classic.id
        let initialPreset: TimerPreset
        if savedPresetID == Keys.customPresetID {
            initialPreset = TimerPreset(
                id: Keys.customPresetID,
                name: "Custom",
                focusMinutes: clampedCustomFocus,
                shortBreakMinutes: clampedCustomBreak,
                longBreakMinutes: min(60, clampedCustomBreak * 3)
            )
        } else {
            initialPreset = TimerPreset.builtIn.first { $0.id == savedPresetID } ?? .classic
        }

        self.selectedPreset = initialPreset
        self.remainingSeconds = initialPreset.durationSeconds(for: .focus)
        self.loadTodayLoops()
    }

    public var customPreset: TimerPreset {
        TimerPreset(
            id: Keys.customPresetID,
            name: "Custom",
            focusMinutes: customFocusMinutes,
            shortBreakMinutes: customBreakMinutes,
            longBreakMinutes: min(60, customBreakMinutes * 3)
        )
    }

    public var allPresets: [TimerPreset] {
        TimerPreset.builtIn + [customPreset]
    }

    public var totalPhaseSeconds: TimeInterval {
        selectedPreset.durationSeconds(for: phase)
    }

    public var progress: Double {
        let total = totalPhaseSeconds
        guard total > 0 else { return 0 }
        let elapsed = max(0, total - remainingSeconds)
        return min(1, max(0, elapsed / total))
    }

    public var formattedTime: String {
        let rounded = max(0, Int(ceil(remainingSeconds)))
        let minutes = rounded / 60
        let seconds = rounded % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    public func toggleStartPause() {
        switch status {
        case .idle, .paused:
            start()
        case .running:
            pause()
        }
    }

    public func start() {
        refreshDailyCounterIfNeeded()
        if remainingSeconds <= 0 {
            remainingSeconds = totalPhaseSeconds
        }
        endDate = clock().addingTimeInterval(remainingSeconds)
        status = .running
        startTicker()
    }

    public func pause() {
        guard status == .running else { return }
        if let endDate {
            remainingSeconds = max(0, endDate.timeIntervalSince(clock()))
        }
        endDate = nil
        status = .paused
        stopTicker()
    }

    public func resetCurrentPhase() {
        stopTicker()
        endDate = nil
        status = .idle
        remainingSeconds = totalPhaseSeconds
    }

    public func skipPhase() {
        stopTicker()
        endDate = nil
        advancePhase(completedNaturally: false)
    }

    public func selectPreset(_ preset: TimerPreset) {
        selectedPreset = preset
        defaults.set(preset.id, forKey: Keys.selectedPresetID)
        stopTicker()
        endDate = nil
        phase = .focus
        status = .idle
        remainingSeconds = preset.durationSeconds(for: .focus)
    }

    public func tick() {
        guard status == .running, let endDate else { return }
        let remaining = endDate.timeIntervalSince(clock())
        if remaining <= 0 {
            remainingSeconds = 0
            stopTicker()
            self.endDate = nil
            completeCurrentPhase()
        } else {
            remainingSeconds = remaining
        }
    }

    private func applyCustomPreset() {
        let updated = customPreset
        selectedPreset = updated
        if status == .idle {
            remainingSeconds = updated.durationSeconds(for: phase)
        }
    }

    private func completeCurrentPhase() {
        let finishedPhase = phase
        if finishedPhase == .focus {
            refreshDailyCounterIfNeeded()
            todayLoops += 1
            saveTodayLoops()
        }
        onPhaseCompleted?(finishedPhase)
        advancePhase(completedNaturally: true)
    }

    private func advancePhase(completedNaturally: Bool) {
        switch phase {
        case .focus:
            if completedNaturally {
                completedFocusInCycle += 1
            }
            if completedFocusInCycle >= Self.loopsPerCycle {
                phase = .longBreak
            } else {
                phase = .shortBreak
            }
        case .shortBreak:
            phase = .focus
        case .longBreak:
            completedFocusInCycle = 0
            phase = .focus
        }

        remainingSeconds = selectedPreset.durationSeconds(for: phase)
        if completedNaturally && autoStartNextPhase {
            start()
        } else {
            status = .idle
        }
    }

    private func startTicker() {
        stopTicker()
        tickerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(250))
                guard !Task.isCancelled else { break }
                self?.tick()
            }
        }
    }

    private func stopTicker() {
        tickerTask?.cancel()
        tickerTask = nil
    }

    private func currentDateStamp() -> String {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month, .day], from: clock())
        return String(
            format: "%04d-%02d-%02d",
            components.year ?? 0,
            components.month ?? 0,
            components.day ?? 0
        )
    }

    private func loadTodayLoops() {
        let stamp = currentDateStamp()
        let savedStamp = defaults.string(forKey: Keys.todayDateStamp)
        if savedStamp == stamp {
            todayLoops = defaults.integer(forKey: Keys.todayLoops)
        } else {
            todayLoops = 0
            defaults.set(stamp, forKey: Keys.todayDateStamp)
            defaults.set(0, forKey: Keys.todayLoops)
        }
    }

    private func refreshDailyCounterIfNeeded() {
        let stamp = currentDateStamp()
        if defaults.string(forKey: Keys.todayDateStamp) != stamp {
            todayLoops = 0
            defaults.set(stamp, forKey: Keys.todayDateStamp)
            defaults.set(0, forKey: Keys.todayLoops)
        }
    }

    private func saveTodayLoops() {
        defaults.set(currentDateStamp(), forKey: Keys.todayDateStamp)
        defaults.set(todayLoops, forKey: Keys.todayLoops)
    }
}

