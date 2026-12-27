import AppKit
import SwiftUI
import FocusLoopCore

struct PopoverContentView: View {
    @ObservedObject var engine: FocusTimerEngine
    @ObservedObject var launchAtLogin: LaunchAtLoginManager
    let isWindowMode: Bool
    var isFloating: Binding<Bool>? = nil
    var onOpenMainWindow: (() -> Void)? = nil

    @State private var showSettings = false

    private var accent: Color {
        FocusTheme.accent(for: engine.phase)
    }

    var body: some View {
        ZStack {
            // Subtle ambient top glow matching current phase
            RadialGradient(
                colors: [
                    accent.opacity(engine.status == .running ? 0.16 : 0.08),
                    Color.clear
                ],
                center: .top,
                startRadius: 10,
                endRadius: 230
            )
            .ignoresSafeArea()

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
            .padding(.horizontal, 20)
            .padding(.top, isWindowMode ? 10 : 18)
            .padding(.bottom, 18)
        }
        .frame(width: 320)
        .background(FocusTheme.background)
        .foregroundStyle(FocusTheme.textPrimary)
        .animation(.easeOut(duration: 0.22), value: showSettings)
        .animation(.easeOut(duration: 0.3), value: engine.phase)
    }

    private var headerRow: some View {
        HStack(spacing: 8) {
            HStack(spacing: 7) {
                ZStack {
                    Circle()
                        .fill(accent.opacity(0.22))
                        .frame(width: 16, height: 16)
                    Circle()
                        .stroke(accent, lineWidth: 1.8)
                        .frame(width: 10, height: 10)
                    Circle()
                        .fill(accent)
                        .frame(width: 3.5, height: 3.5)
                }

                VStack(alignment: .leading, spacing: 1) {
                    Text("FOCUSLOOP")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .tracking(1.6)
                        .foregroundStyle(FocusTheme.textPrimary.opacity(0.9))
                    Link("by DigiRevLabs", destination: URL(string: "https://digirevlabs.com")!)
                        .font(.system(size: 9, weight: .medium, design: .monospaced))
                        .foregroundStyle(accent.opacity(0.85))
                }
            }

            Spacer()

            // 4-loop cycle progress pills
            HStack(spacing: 4) {
                ForEach(0..<FocusTimerEngine.loopsPerCycle, id: \.self) { index in
                    Capsule()
                        .fill(
                            index < engine.completedFocusInCycle
                                ? accent
                                : Color.white.opacity(0.14)
                        )
                        .frame(width: index < engine.completedFocusInCycle ? 12 : 6, height: 5)
                        .animation(.easeOut(duration: 0.25), value: engine.completedFocusInCycle)
                }
            }
            .help("Completed focus loops in current 4-loop cycle")

            if isWindowMode, let isFloating {
                Button {
                    isFloating.wrappedValue.toggle()
                } label: {
                    Image(systemName: isFloating.wrappedValue ? "pin.fill" : "pin")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(isFloating.wrappedValue ? accent : FocusTheme.textMuted)
                        .frame(width: 24, height: 24)
                        .background(
                            isFloating.wrappedValue
                                ? accent.opacity(0.14)
                                : Color.white.opacity(0.05)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
                .buttonStyle(.plain)
                .help(isFloating.wrappedValue ? "Unpin from top" : "Pin window on top")
            } else if let onOpenMainWindow {
                Button {
                    onOpenMainWindow()
                } label: {
                    Image(systemName: "macwindow")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(FocusTheme.textMuted)
                        .frame(width: 24, height: 24)
                        .background(Color.white.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
                .buttonStyle(.plain)
                .help("Open FocusLoop window")
            }
        }
    }

    private var timerRing: some View {
        ZStack {
            // Precision instrument tick marks
            ForEach(0..<60, id: \.self) { tick in
                let isMajor = tick % 5 == 0
                Rectangle()
                    .fill(Color.white.opacity(isMajor ? 0.16 : 0.06))
                    .frame(width: isMajor ? 1.5 : 1, height: isMajor ? 7 : 4)
                    .offset(y: -96)
                    .rotationEffect(.degrees(Double(tick) * 6))
            }

            // Inner dial backing
            Circle()
                .fill(FocusTheme.surface.opacity(0.75))
                .frame(width: 170, height: 170)
                .overlay(
                    Circle()
                        .stroke(FocusTheme.border, lineWidth: 1)
                )

            // Base track ring
            Circle()
                .stroke(Color.white.opacity(0.07), lineWidth: 7)
                .frame(width: 162, height: 162)

            // Soft glow behind active progress arc
            Circle()
                .trim(from: 0, to: engine.progress)
                .stroke(
                    accent.opacity(0.35),
                    style: StrokeStyle(lineWidth: 12, lineCap: .round)
                )
                .frame(width: 162, height: 162)
                .rotationEffect(.degrees(-90))
                .blur(radius: 6)

            // Crisp active progress arc
            Circle()
                .trim(from: 0, to: engine.progress)
                .stroke(
                    accent,
                    style: StrokeStyle(lineWidth: 7, lineCap: .round)
                )
                .frame(width: 162, height: 162)
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.25), value: engine.progress)

            VStack(spacing: 6) {
                Text(engine.phase.shortLabel)
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(2.0)
                    .foregroundStyle(accent)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(accent.opacity(0.12))
                    .clipShape(Capsule())

                Text(engine.formattedTime)
                    .font(.system(size: 40, weight: .bold, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(FocusTheme.textPrimary)

                Text(statusSubtitle)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(FocusTheme.textMuted)
            }
        }
        .frame(width: 204, height: 204)
        .padding(.vertical, 2)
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
                        .font(.system(size: 12, weight: .bold))
                    Text(engine.status == .running ? "Pause" : (engine.status == .paused ? "Resume" : "Start Focus"))
                        .font(.system(size: 13, weight: .semibold))
                }
                .frame(maxWidth: .infinity)
                .frame(height: 38)
                .background(accent)
                .foregroundStyle(Color.black)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .shadow(color: accent.opacity(0.28), radius: 10, y: 3)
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
                .font(.system(size: 13, weight: .semibold))
                .frame(width: 38, height: 38)
                .background(FocusTheme.surface)
                .foregroundStyle(FocusTheme.textPrimary)
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(FocusTheme.border, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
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
                    .padding(.vertical, 8)
                    .background(isSelected ? accent.opacity(0.14) : FocusTheme.surface)
                    .foregroundStyle(isSelected ? FocusTheme.textPrimary : FocusTheme.textMuted)
                    .overlay(
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .stroke(
                                isSelected ? accent.opacity(0.5) : FocusTheme.border,
                                lineWidth: 1
                            )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var settingsPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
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

                Divider().overlay(FocusTheme.border)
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
            HStack(spacing: 5) {
                Circle()
                    .fill(engine.todayLoops > 0 ? accent : FocusTheme.textMuted.opacity(0.4))
                    .frame(width: 5, height: 5)
                Text(engine.todayLoops == 1 ? "1 loop today" : "\(engine.todayLoops) loops today")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(FocusTheme.textMuted)
            }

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
            .padding(.leading, 10)
            .help("Quit FocusLoop")
            .keyboardShortcut("q", modifiers: .command)
        }
    }
}
