import SwiftUI

struct WelcomeView: View {
    let onContinue: () -> Void

    var body: some View {
        ZStack {
            VStack(spacing: 18) {
                // Brand emblem
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(FocusTheme.surface)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(FocusTheme.border, lineWidth: 1)
                        )
                        .frame(width: 56, height: 56)
                    Circle()
                        .stroke(Color.white.opacity(0.10), lineWidth: 4)
                        .frame(width: 36, height: 36)
                    Circle()
                        .trim(from: 0, to: 0.74)
                        .stroke(
                            FocusTheme.focusAccent,
                            style: StrokeStyle(lineWidth: 4, lineCap: .round)
                        )
                        .frame(width: 36, height: 36)
                        .rotationEffect(.degrees(-90))
                    Circle()
                        .fill(FocusTheme.textPrimary)
                        .frame(width: 5, height: 5)
                }
                .padding(.top, 8)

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
                    .frame(height: 36)
                    .background(FocusTheme.textPrimary)
                    .foregroundStyle(FocusTheme.background)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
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

