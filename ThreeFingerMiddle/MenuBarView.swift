import SwiftUI
import ServiceManagement

struct MenuBarView: View {
    @EnvironmentObject var appState: AppState
    @State private var launchAtLogin: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Image(systemName: "hand.tap.fill")
                    .font(.title2)
                    .foregroundColor(.accentColor)
                Text("Three-Finger Middle")
                    .font(.headline)
            }
            .padding(.bottom, 4)

            Divider()

            // Permission warning if needed
            if !appState.hasAccessibilityPermission {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                    Text("Accessibility permission required")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Button("Grant Permission") {
                    appState.requestAccessibilityPermission()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)

                Divider()
            }

            // Main toggle
            Toggle(isOn: $appState.isEnabled) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Enable")
                        .font(.body)
                    Text("Three-finger tap → Middle-click")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .toggleStyle(.switch)
            .disabled(!appState.hasAccessibilityPermission)

            Divider()

            // Launch at login
            Toggle("Launch at Login", isOn: $launchAtLogin)
                .toggleStyle(.switch)
                .onChange(of: launchAtLogin) { newValue in
                    LaunchAtLoginManager.setEnabled(newValue)
                }

            Divider()

            // Status
            HStack {
                Circle()
                    .fill(appState.isEnabled && appState.hasAccessibilityPermission ? Color.green : Color.gray)
                    .frame(width: 8, height: 8)
                Text(statusText)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Divider()

            // Quit button
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
        .padding(16)
        .frame(width: 260)
        .onAppear {
            launchAtLogin = LaunchAtLoginManager.isEnabled
            appState.checkAccessibilityPermission()
        }
    }

    private var statusText: String {
        if !appState.hasAccessibilityPermission {
            return "Waiting for permission..."
        } else if appState.isEnabled {
            return "Active - listening for gestures"
        } else {
            return "Disabled"
        }
    }
}
