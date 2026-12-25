import SwiftUI

struct WelcomeView: View {
    let onContinue: () -> Void

    var body: some View {
        ZStack {
            RadialGradient(
                colors: [
                    FocusTheme.focusAccent.opacity(0.18),
                    Color.clear
                ],
                center: .top,
                startRadius: 10,
                endRadius: 240
            )
            .ignoresSafeArea()

            VStack(spacing: 18) {
                // Brand emblem
                ZStack {
                    Circle()
                        .fill(FocusTheme.focusAccent.opacity(0.14))
                        .frame(width: 64, height: 64)
                    Circle()
                        .stroke(Color.white.opacity(0.10), lineWidth: 5)
                        .frame(width: 44, height: 44)
                    Circle()
                        .trim(from: 0, to: 0.74)
                        .stroke(
                            FocusTheme.focusAccent,
                            style: StrokeStyle(lineWidth: 5, lineCap: .round)
                        )
                        .frame(width: 44, height: 44)
                        .rotationEffect(.degrees(-90))
                        .shadow(color: FocusTheme.focusAccent.opacity(0.6), radius: 6)
                    Circle()
                        .fill(FocusTheme.textPrimary)
                        .frame(width: 6, height: 6)
                }
                .padding(.top, 6)

                VStack(spacing: 6) {
                    Text("Welcome to FocusLoop")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundStyle(FocusTheme.textPrimary)

                    Text("by DigiRevLabs")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .tracking(1.4)
                        .foregroundStyle(FocusTheme.focusAccent)
                }

                // Menu-bar pointer callout
                VStack(alignment: .leading, spacing: 11) {
                    featureRow(
                        icon: "menubar.arrow.up.rectangle",
                        title: "Lives in your top menu bar",
                        subtitle: "Look for the ring icon in the top-right toolbar. Even if you close this window, FocusLoop stays ready up there."
                    )

                    featureRow(
                        icon: "pin",
                        title: "Pin it or tuck it away",
                        subtitle: "Use the Pin button to keep the timer floating above your work, or run it quietly from the menu bar."
                    )

                    featureRow(
                        icon: "lock.shield",
                        title: "Zero accounts. Zero tracking.",
                        subtitle: "Everything stays 100% offline on your Mac. Press Space anytime to start or pause."
                    )
                }
                .padding(14)
                .background(FocusTheme.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(FocusTheme.border, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                Button(action: onContinue) {
                    HStack(spacing: 6) {
                        Text("Got it — Start Focusing")
                            .font(.system(size: 13, weight: .semibold))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 12, weight: .bold))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 38)
                    .background(FocusTheme.focusAccent)
                    .foregroundStyle(Color.black)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .shadow(color: FocusTheme.focusAccent.opacity(0.28), radius: 10, y: 3)
                }
                .buttonStyle(.plain)
                .keyboardShortcut(.return, modifiers: [])
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 20)
        }
        .frame(width: 340)
        .background(FocusTheme.background)
        .foregroundStyle(FocusTheme.textPrimary)
    }

    private func featureRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(FocusTheme.focusAccent)
                .frame(width: 24, height: 24)
                .background(FocusTheme.focusAccent.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(FocusTheme.textPrimary)
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(FocusTheme.textMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

