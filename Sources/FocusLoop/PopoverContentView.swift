import AppKit
import SwiftUI
import FocusLoopCore

struct PopoverContentView: View {
    @Bindable var engine: FocusTimerEngine
    let launchAtLogin: LaunchAtLoginManager

    @State private var showSettings = false

    private var accent: Color {
        FocusTheme.accent(for: engine.phase)
    }

    var body: some View {
        VStack(spacing: 16) {
            headerRow
            timerRing
            controlsRow
            presetRow
            if showSettings {
                settingsPanel
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
            footerRow
        }
        .padding(18)
        .frame(width: 304)
        .background(FocusTheme.background)
        .foregroundStyle(FocusTheme.textPrimary)
        .animation(.snappy(duration: 0.2), value: showSettings)
        .animation(.easeOut(duration: 0.25), value: engine.phase)
    }

    private var headerRow: some View {
        HStack {
            HStack(spacing: 6) {
                Circle()
                    .fill(accent)
                    .frame(width: 7, height: 7)
                Text("FOCUSLOOP")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .tracking(1.4)
                    .foregroundStyle(FocusTheme.textMuted)
            }

            Spacer()

            HStack(spacing: 4) {
                ForEach(0..<FocusTimerEngine.loopsPerCycle, id: \.self) { index in
                    Circle()
                        .fill(
                            index < engine.completedFocusInCycle
                                ? accent
                                : Color.white.opacity(0.14)
                        )
                        .frame(width: 6, height: 6)
                }
            }
            .help("Completed focus loops in current 4-loop cycle")
        }
    }

    private var timerRing: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.08), lineWidth: 6)

            Circle()
                .trim(from: 0, to: engine.progress)
                .stroke(
                    accent,
                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.25), value: engine.progress)

            VStack(spacing: 6) {
                Text(engine.phase.shortLabel)
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .tracking(1.6)
                    .foregroundStyle(accent)

                Text(engine.formattedTime)
                    .font(.system(size: 42, weight: .bold, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(FocusTheme.textPrimary)

                Text(statusSubtitle)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(FocusTheme.textMuted)
            }
        }
        .frame(width: 176, height: 176)
        .padding(.vertical, 4)
    }

    private var statusSubtitle: String {
        switch engine.status {
        case .idle:
            return "Ready • \(engine.selectedPreset.name)"
        case .running:
            return engine.phase == .focus ? "Stay in the flow" : "Step away & recharge"
        case .paused:
            return "Paused"
        }
    }

    private var controlsRow: some View {
        HStack(spacing: 10) {
            iconActionButton(
                systemName: "arrow.counterclockwise",
                help: "Reset timer"
            ) {
                engine.resetCurrentPhase()
            }

            Button {
                engine.toggleStartPause()
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: engine.status == .running ? "pause.fill" : "play.fill")
                        .font(.system(size: 12, weight: .semibold))
                    Text(engine.status == .running ? "Pause" : (engine.status == .paused ? "Resume" : "Start"))
                        .font(.system(size: 13, weight: .semibold))
                }
                .frame(maxWidth: .infinity)
                .frame(height: 36)
                .background(accent)
                .foregroundStyle(Color.black)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.space, modifiers: [])

            iconActionButton(
                systemName: "forward.end.fill",
                help: "Skip to next phase"
            ) {
                engine.skipPhase()
            }
        }
    }

    private func iconActionButton(
        systemName: String,
        help: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 13, weight: .medium))
                .frame(width: 36, height: 36)
                .background(FocusTheme.surface)
                .foregroundStyle(FocusTheme.textPrimary)
                .overlay(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .stroke(FocusTheme.border, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        }
        .buttonStyle(.plain)
        .help(help)
    }

    private var presetRow: some View {
        HStack(spacing: 6) {
            ForEach(engine.allPresets) { preset in
                let isSelected = engine.selectedPreset.id == preset.id
                Button {
                    engine.selectPreset(preset)
                } label: {
                    VStack(spacing: 2) {
                        Text(preset.name)
                            .font(.system(size: 11, weight: .semibold))
                        Text(preset.summary)
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(isSelected ? accent : FocusTheme.textMuted)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 7)
                    .background(isSelected ? accent.opacity(0.14) : FocusTheme.surface)
                    .foregroundStyle(isSelected ? FocusTheme.textPrimary : FocusTheme.textMuted)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(
                                isSelected ? accent.opacity(0.45) : FocusTheme.border,
                                lineWidth: 1
                            )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var settingsPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            Divider().overlay(FocusTheme.border)

            if engine.selectedPreset.id == "custom" {
                HStack {
                    Text("Focus (min)")
                        .font(.system(size: 12))
                        .foregroundStyle(FocusTheme.textMuted)
                    Spacer()
                    Stepper(
                        "\(engine.customFocusMinutes)",
                        value: $engine.customFocusMinutes,
                        in: 1...180
                    )
                    .font(.system(size: 12, design: .monospaced))
                }

                HStack {
                    Text("Break (min)")
                        .font(.system(size: 12))
                        .foregroundStyle(FocusTheme.textMuted)
                    Spacer()
                    Stepper(
                        "\(engine.customBreakMinutes)",
                        value: $engine.customBreakMinutes,
                        in: 1...60
                    )
                    .font(.system(size: 12, design: .monospaced))
                }
            }

            Toggle("Completion chime", isOn: $engine.soundEnabled)
                .toggleStyle(.switch)
                .controlSize(.small)
                .font(.system(size: 12))

            Toggle("Auto-start next phase", isOn: $engine.autoStartNextPhase)
                .toggleStyle(.switch)
                .controlSize(.small)
                .font(.system(size: 12))

            Toggle(
                "Launch at login",
                isOn: Binding(
                    get: { launchAtLogin.isEnabled },
                    set: { launchAtLogin.setEnabled($0) }
                )
            )
            .toggleStyle(.switch)
            .controlSize(.small)
            .font(.system(size: 12))

            if let statusMessage = launchAtLogin.statusMessage {
                Text(statusMessage)
                    .font(.system(size: 10))
                    .foregroundStyle(FocusTheme.longBreakAccent)
            }
        }
        .padding(12)
        .background(FocusTheme.surface)
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(FocusTheme.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var footerRow: some View {
        HStack {
            Text(engine.todayLoops == 1 ? "1 loop today" : "\(engine.todayLoops) loops today")
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(FocusTheme.textMuted)

            Spacer()

            Button {
                showSettings.toggle()
            } label: {
                Image(systemName: showSettings ? "slider.horizontal.3" : "gearshape")
                    .font(.system(size: 12))
                    .foregroundStyle(showSettings ? accent : FocusTheme.textMuted)
            }
            .buttonStyle(.plain)
            .help("Preferences")

            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                Image(systemName: "power")
                    .font(.system(size: 12))
                    .foregroundStyle(FocusTheme.textMuted)
            }
            .buttonStyle(.plain)
            .padding(.leading, 8)
            .help("Quit FocusLoop")
            .keyboardShortcut("q", modifiers: .command)
        }
    }
}

