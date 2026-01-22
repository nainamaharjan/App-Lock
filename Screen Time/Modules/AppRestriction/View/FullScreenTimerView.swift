import SwiftUI
import UIKit

struct FullScreenTimerView: View {
    @Environment(\.dismiss) private var dismiss

    // 30 minutes in seconds
    @State private var totalSeconds: Int = 30 * 60
    @State private var remainingSeconds: Int = 30 * 60
    @State private var timer: Timer? = nil
    @State private var showGuidedAccessAlert: Bool = false
    @State private var guidedAccessEnabled: Bool = UIAccessibility.isGuidedAccessEnabled
    let session: FocusSessionData
    @State private var showAlert: Bool = false
    
    var sessionCompleted: (() -> Void)?

    var body: some View {
            VStack(spacing: 32) {
                HStack {
                    // Guided Access status pill (top-left)
                    HStack(spacing: 6) {
                        Image(systemName: guidedAccessEnabled ? "checkmark.shield.fill" : "exclamationmark.triangle.fill")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(guidedAccessEnabled ? .green : .orange)
                        Text(guidedAccessEnabled ? "Guided Access On" : "Guided Access Off")
                            .font(.caption).bold()
                            .foregroundColor(guidedAccessEnabled ? .green : .orange)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background((guidedAccessEnabled ? Color.green : Color.orange).opacity(0.15))
                    .clipShape(Capsule())

                    Spacer()

                    Button(action: {
                        if guidedAccessEnabled {
                            showGuidedAccessAlert = true
                        } else {
                            dismiss()
                        }  }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.blue)
                            .frame(width: 36, height: 36)
                            .overlay(
                                Circle()
                                    .stroke(Color.blue, lineWidth: 2)
                            )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)

                Spacer()

                // Circular progress + time
                ZStack {
                    // Background track
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 18)
                        .frame(width: 240, height: 240)

                    // Progress ring with gradient
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            AngularGradient(
                                gradient: Gradient(colors: [Color.blue.opacity(0.2), Color.blue, Color.blue.opacity(0.2)]),
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 18, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .frame(width: 240, height: 240)

                    // Time label
                    VStack(spacing: 8) {
                        Text(timeString)
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .monospacedDigit()
                        Text("remaining")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()
                
                !guidedAccessEnabled ? Text("To start Timer, triple-press the side (power) button.")
                    .font(.headline)
                    .bold()
                    .foregroundColor(.blue)
                    .multilineTextAlignment(.center)
                    .cardStyle()
                    .padding(.all, 16)
                
                : nil
                
                Spacer()
        }
        .background(Color("backgroundColor"))
        .onAppear {
            self.totalSeconds = session.timeLimitMinutes * 60
            self.remainingSeconds = session.timeLimitMinutes * 60
            guidedAccessEnabled = UIAccessibility.isGuidedAccessEnabled
        }
        .onReceive(NotificationCenter.default.publisher(for: UIAccessibility.guidedAccessStatusDidChangeNotification)) { _ in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                guidedAccessEnabled = UIAccessibility.isGuidedAccessEnabled
                print("notification recieved: \(guidedAccessEnabled)")
                if guidedAccessEnabled {
                    startTimer()
//                    let endHour = session.timeLimitMinutes / 60
//                    let endMins = session.timeLimitMinutes % 60
//                    MySchedule.setSchedule(endHour: endHour, endMins: endMins)
                }
            }
        }
//        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
//            DispatchQueue.main.async {
//                guidedAccessEnabled = UIAccessibility.isGuidedAccessEnabled
//                if guidedAccessEnabled {
//                    startTimer()
//                    MySchedule.setSchedule(endHour: endHour, endMins: endMins)
//                }
////                print("another notification recieved: \(guidedAccessEnabled)")
//            }
//        }
        .onDisappear {
            stopTimer()
        }
        .customAlert(
            isPresented: $showGuidedAccessAlert,
            title: "Disabled while Block Mode",
            message: "To disable Block Mode, triple-press the side (power) button.",
            dismissTitle: "Got it"
        )
    }

    private var progress: CGFloat {
        guard totalSeconds > 0 else { return 0 }
        let elapsed = totalSeconds - remainingSeconds
        return CGFloat(max(0, min(1, Double(elapsed) / Double(totalSeconds))))
    }

    private var timeString: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if remainingSeconds > 0 {
                remainingSeconds -= 1
            } else {
                stopTimer()
                sessionCompleted?()
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
//        dismiss()
    }
}

//#Preview {
//    FullScreenTimerView(session: FocusSessionData(timeLimitMinutes: <#T##Int#>, title: <#T##String#>, selectionToEncourage: <#T##FamilyActivitySelection#>, isEnabled: <#T##Bool#>, isBlockMode: <#T##Bool#>))
//}
