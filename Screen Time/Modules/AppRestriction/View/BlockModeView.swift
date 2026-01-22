import SwiftUI
import UIKit

struct BlockModeView: View {
    @State private var showTimer: Bool = true
    @State private var durationMinutes: Int = 15
    @State private var showGuidedAccessAlert: Bool = false
    var startTapped: (() -> Void)?
    let session: FocusSessionData

    @State private var guidedAccessEnabled: Bool = UIAccessibility.isGuidedAccessEnabled
    @State private var showFullScreenTimer: Bool = false

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {

                // Guided Access status card
                VStack(alignment: .leading, spacing: 8) {
//                    HStack(spacing: 10) {
//                        Image(systemName: guidedAccessEnabled ? "checkmark.shield.fill" : "exclamationmark.triangle.fill")
//                            .foregroundColor(guidedAccessEnabled ? .green : .orange)
//                        Text("Guided Access")
//                            .font(.headline)
//                            .foregroundColor(.primary)
//                        Spacer()
//                        Text(guidedAccessEnabled ? "Enabled" : "Disabled")
//                            .font(.subheadline).bold()
//                            .foregroundColor(guidedAccessEnabled ? .green : .orange)
//                            .padding(.horizontal, 10)
//                            .padding(.vertical, 6)
//                            .background((guidedAccessEnabled ? Color.green : Color.orange).opacity(0.15))
//                            .clipShape(Capsule())
//                    }
                    Text("Guided Access keeps your device focused on a single app.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    
                    !guidedAccessEnabled ?
                    Text("Open Settings > Accessibility > Guided Access, then turn it on.")
                        .font(.footnote)
                        .foregroundColor(.secondary) : nil
                    !guidedAccessEnabled ?
                    Text("Tap to go to settings")
                        .font(.footnote)
                        .foregroundColor(.blue) : nil
                }
                .onTapGesture {
                    if !guidedAccessEnabled {
//                        self.openGuidedAccessSettings()
//                        self.openSystemSettingsApp()
                        Task {
                            try? await AccessibilitySettings.openSettings(for: .personalVoiceAllowAppsToRequestToUse)
                        }
                    }
                }
                .cardStyle()

                // Timer visibility card
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "clock")
                            .foregroundColor(.blue)
                        Text("Change Duration")
                            .font(.headline)
                        Spacer()
                        Toggle("", isOn: $showTimer)
                            .labelsHidden()
                    }
                    if showTimer {
                        HStack(spacing: 12) {
                            Stepper("Duration: \(durationMinutes) min", value: $durationMinutes, in: 1...180)
                                .font(.subheadline)
                        }
                        .padding(.top, 4)
                    }
                }
                .cardStyle()

                // Timer preview card
                if showTimer {
                    VStack(alignment: .center, spacing: 8) {
                        Text("Timer Preview")
                            .font(.headline)
                        Text("\(durationMinutes):00")
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundColor(.blue)
                    }
                    .cardStyle()
                }

                Spacer(minLength: 12)

                // Start button
                Button(action: {
//                    startTapped?()
                    showFullScreenTimer = true
                }) {
                    Label("Start", systemImage: "play.fill")
                        .primaryButtonStyle(color: .blue)
                }
            }
            .onAppear {
                // Refresh on appear in case status changed before the view was shown
                guidedAccessEnabled = UIAccessibility.isGuidedAccessEnabled
                durationMinutes = session.timeLimitMinutes
            }
            .onReceive(NotificationCenter.default.publisher(for: UIAccessibility.guidedAccessStatusDidChangeNotification)) { _ in
                // Update state when Guided Access changes
                guidedAccessEnabled = UIAccessibility.isGuidedAccessEnabled
            }
            .padding()
            .background(Color("backgroundColor").ignoresSafeArea())
            .navigationTitle("Block Mode")
            .fullScreenCover(isPresented: $showFullScreenTimer) {
                FullScreenTimerView(session: session)
            }
        }
    }
    
    private func openSystemSettingsApp() {
        // Undocumented, may break or be rejected
        if let url = URL(string: "App-Prefs:") {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        } else if let url = URL(string: "prefs:root=General") {
            // Older/alternate private scheme — also unsupported
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
    
    private func openGuidedAccessSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}
// MARK: - Card Style
private struct CardStyleModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    func body(content: Content) -> some View {
        content
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background((colorScheme == .dark ? Color.white.opacity(0.06) : Color.white))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.3 : 0.08), radius: 8, x: 0, y: 4)
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardStyleModifier())
    }
}

 struct CustomAlertView: View {
    let title: String
    let message: String
    let dismissTitle: String
    let onDismiss: () -> Void
     
    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            VStack(spacing: 12) {
                Image(systemName:"checkmark.shield.fill")
                    .resizable()
                    .scaledToFit()
                               .foregroundColor(.green)
                               .frame(width: 100, height: 100)
                Text(title)
                    .font(.headline)
                Text(message)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                Button(action: onDismiss) {
                    Text(dismissTitle)
                        .bold()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.blue.opacity(0.15))
                        .foregroundColor(.blue)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

            }
            .padding(16)
            .frame(maxWidth: 360)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(UIColor.systemBackground))
                    .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
            )
            .padding()
        }
        .transition(.opacity.combined(with: .scale))
        .animation(.easeInOut(duration: 0.2), value: UUID())
    }
}

struct CustomAlertPresenter<Content: View>: View {
    @Binding var isPresented: Bool
    let title: String
    let message: String
    let dismissTitle: String
    let content: Content

    init(isPresented: Binding<Bool>, title: String, message: String, dismissTitle: String = "OK", @ViewBuilder content: () -> Content) {
        self._isPresented = isPresented
        self.title = title
        self.message = message
        self.dismissTitle = dismissTitle
        self.content = content()
    }

    var body: some View {
        ZStack {
            content
            if isPresented {
                CustomAlertView(title: title, message: message, dismissTitle: dismissTitle) {
                    isPresented = false
                }
            }
        }
    }
}

 extension View {
    func customAlert(isPresented: Binding<Bool>, title: String, message: String, dismissTitle: String = "OK") -> some View {
        CustomAlertPresenter(isPresented: isPresented, title: title, message: message, dismissTitle: dismissTitle) {
            self
        }
    }
}

