import SwiftUI

struct SessionCardView: View {
    let session: FocusSessionData
    @Binding var selectedSession: FocusSessionData?
    var showBlockMode: (() -> Void)?
    let onEnableShield: (Bool, FocusSessionData) -> Void
    let onShowToastEnabled: () -> Void

    @State private var remainingSeconds: Int = 0
    @State private var timer: Timer? = nil

    private func remainingSecondsUntilLockExpiration(from date: Date?) -> Int? {
        guard let date = date else { return nil }
        let secondsRemaining = Int(date.timeIntervalSince(Date()))
        return max(0, secondsRemaining)
    }

    private func hasExpired(lockedUpTo date: Date?) -> Bool {
        guard let date = date else { return false }
        return Date() >= date
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 8) {
                // Icons row
                HStack(spacing: 6) {
                    ForEach(
                        Array(session.selectionToEncourage.applicationTokens)
                            .sorted { String(describing: $0) < String(describing: $1) }
                            .prefix(2),
                        id: \.self
                    ) { app in
                        ZStack {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(.clear)
                            VStack {
                                Label(app)
                                    .labelStyle(.iconOnly)
                                    .scaleEffect(1.6)
                                    .frame(width: 12, height: 12)
                                    .padding(.horizontal, 2)
                            }
                            .padding(4)
                            .multilineTextAlignment(.center)
                        }
                        .frame(width: 18, height: 18)
                        .padding(2)
                    }
                    if Array(session.selectionToEncourage.applicationTokens).count > 2 {
                        Text(" + \(Array(session.selectionToEncourage.applicationTokens).count - 2)")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .frame(minWidth: 40)
                    }
                }
                Spacer()
                if session.isEnabled {
                    let hours = remainingSeconds / 3600
                    let minutes = (remainingSeconds % 3600) / 60
                    let seconds = remainingSeconds % 60

                    Text(
                        hours > 0
                        ? String(format: "%02d:%02d:%02d", hours, minutes, seconds)   // HH:MM:SS when >= 1 hour
                        : String(format: "%02d:%02d", minutes, seconds)               // MM:SS otherwise
                    )
                    .font(.headline.monospacedDigit())
                    .foregroundColor(.primary)
//                    Text(String(format: "%02d:%02d", remainingSeconds / 60, remainingSeconds % 60))
//                        .font(.headline.monospacedDigit())
//                        .foregroundColor(.primary)
                }
                Spacer()

                Text(session.isEnabled ? "Active" : "Paused")
                    .font(.caption).bold()
                    .foregroundColor(session.isEnabled ? Color.green : Color.gray)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background((session.isEnabled ? Color.green : Color.gray).opacity(0.15))
                    .clipShape(Capsule())
            }
            // Title
            
            HStack {
                Text(session.title)
                    .font(.headline)
                Spacer()
                HStack(spacing: 4) {
                    Text("duration:")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    // Assuming session.duration is in seconds; format as mm:ss
                    let totalMinutes = session.timeLimitMinutes
                    let hours = totalMinutes / 60
                    let minutes = totalMinutes % 60
                    Text(hours > 0 ? "\(hours)h \(minutes)m" : "\(minutes)m")
                        .font(.subheadline.monospacedDigit())
                        .foregroundColor(.secondary)
                }
            }
            // Bottom row: checkbox + app count and blocked toggle
            HStack {
                HStack(spacing: 8) {
                    let appCount = session.selectionToEncourage.applicationTokens.count
                    Text("\(appCount) \(appCount == 1 ? "app" : "apps")")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
                HStack(spacing: 8) {
                    Label(session.isBlockMode ? "Blocked mode" : "Soft Mode", systemImage: session.isBlockMode ? "hand.raised.fill" : "timer")
                        .foregroundColor(session.isBlockMode ? .blue : .orange)
                        .bold()
                    Toggle("",
                           isOn: Binding<Bool>(
                               get: { session.isEnabled },
                               set: { newValue in
                                   if session.isBlockMode {
                                       if newValue {
                                           selectedSession = session
                                           self.showBlockMode?()
                                       } else {
                                           onEnableShield(false, selectedSession ?? session)
                                           FocusSessionStore.shared.setEnabled(for: session.id, to: newValue)
                                       }
                                   } else {
                                       onShowToastEnabled()
                                       onEnableShield(newValue, session)
                                   }
                               }
                           )
                    )
                    .labelsHidden()
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
        .onAppear {
            // Stop any existing timer
            timer?.invalidate()
            timer = nil

            // Compute remaining seconds prioritizing lockedUpTo if available
            if let secondsLeft = remainingSecondsUntilLockExpiration(from: session.lockedUpTo) {
                remainingSeconds = max(0, secondsLeft)
            } else {
                remainingSeconds = session.isEnabled ? session.timeLimitMinutes * 60 : 0
            }

            // If already expired, clamp to 0
            if hasExpired(lockedUpTo: session.lockedUpTo) {
                remainingSeconds = 0
                onEnableShield(false, session)
                FocusSessionStore.shared.setEnabled(for: session.id, to: false)
            }

            // Start timer only when session is enabled and time remains
            if session.isEnabled, remainingSeconds > 0 {
                timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                    if remainingSeconds > 0 {
                        remainingSeconds -= 1
                    } else {
                        timer?.invalidate()
                        timer = nil
                        onEnableShield(false, session)
                        FocusSessionStore.shared.setEnabled(for: session.id, to: false)
                    }
                }
            }
        }
        .onChange(of: session.isEnabled) {_ , isEnabled in
            // Stop any running timer
            timer?.invalidate()
            timer = nil

            // Recompute remaining time using lockedUpTo if available
            if let secondsLeft = remainingSecondsUntilLockExpiration(from: session.lockedUpTo) {
                remainingSeconds = max(0, secondsLeft)
            } else {
                remainingSeconds = isEnabled ? session.timeLimitMinutes * 60 : 0
            }

            // Clamp to 0 if expired
            if hasExpired(lockedUpTo: session.lockedUpTo) {
                remainingSeconds = 0
            }

            // Restart timer if enabled and time remains
            if isEnabled, remainingSeconds > 0 {
                timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                    if remainingSeconds > 0 {
                        remainingSeconds -= 1
                    } else {
                        timer?.invalidate()
                        timer = nil
                    }
                }
            }
        }
        .onDisappear {
            // Clean up timer when view disappears
            timer?.invalidate()
            timer = nil
        }
    }
}

//#Preview {
//    // Provide a minimal preview stub if needed; actual FocusSessionData should be supplied by the app.
//    EmptyView()
//}

