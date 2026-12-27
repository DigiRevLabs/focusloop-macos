# FocusLoop for macOS — by [DigiRevLabs](https://digirevlabs.com)

> **Part of the [DigiRevLabs](https://digirevlabs.com) Open-Source Suite** — Explore more native apps, browser tools, and retro games at **[digirevlabs.com](https://digirevlabs.com)**.

A minimal, native macOS menu-bar Pomodoro timer by **DigiRevLabs**.

No accounts. No cloud sync. No analytics. No subscriptions. Just 25 minutes of focus, 5 minutes of rest, and a quiet countdown in your menu bar.

## Features

- **Native SwiftUI menu-bar app** — tiny footprint, zero third-party dependencies, no Dock clutter (`LSUIElement`)
- **Drift-proof countdown** — tracks wall-clock end time so sleep/throttling never skews your session
- **Built-in presets + custom durations** — Classic (`25/5`), Deep (`50/10`), Sprint (`15/3`), or Custom
- **Automatic 4-loop cycle** — switches to a Long Break after 4 completed focus loops
- **Subtle completion chime** — native macOS audio cue (toggleable)
- **Local-only daily counter** — tracks how many loops you completed today on-device only
- **Launch at Login** — optional native `SMAppService` toggle

## Install

### Option 1: Direct Download (GitHub Releases)
1. Download `FocusLoop-<version>-macos.zip` from [Releases](https://github.com/DigiRevLabs/focusloop-macos/releases).
2. Unzip and drag **FocusLoop.app** into `/Applications`.
3. Because this open-source app is not Apple-notarized, macOS Gatekeeper may warn on first open. Run:
   ```bash
   xattr -cr /Applications/FocusLoop.app
   ```
   (or go to **System Settings → Privacy & Security → Open Anyway**).

### Option 2: Build from Source
Requires **macOS 13.0 Ventura or later** (Universal Binary: Apple Silicon & Intel Macs) and Swift 6 (Xcode Command Line Tools):

```bash
git clone https://github.com/DigiRevLabs/focusloop-macos.git
cd focusloop-macos
bash scripts/bundle-app.sh 0.1.0
open dist/FocusLoop.app
```

### Option 3: Homebrew (once `digirevlabs/tap` is published)
```bash
brew tap digirevlabs/tap
brew install --cask focusloop
```

## Development

```bash
# Run unit tests
swift test

# Run directly from CLI
swift run FocusLoop

# Build release Universal .app bundle (arm64 + x86_64)
bash scripts/bundle-app.sh 0.2.2
```

## License

MIT License — Copyright (c) 2026 [DigiRevLabs](https://digirevlabs.com).

