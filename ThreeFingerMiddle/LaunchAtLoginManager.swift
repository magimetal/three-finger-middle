import Foundation
import ServiceManagement

/// Manages launch at login functionality using SMAppService
struct LaunchAtLoginManager {

    /// Check if app is registered to launch at login
    static var isEnabled: Bool {
        if #available(macOS 13.0, *) {
            return SMAppService.mainApp.status == .enabled
        }
        return false
    }

    /// Enable or disable launch at login
    static func setEnabled(_ enabled: Bool) {
        if #available(macOS 13.0, *) {
            do {
                if enabled {
                    try SMAppService.mainApp.register()
                    print("Registered for launch at login")
                } else {
                    try SMAppService.mainApp.unregister()
                    print("Unregistered from launch at login")
                }
            } catch {
                print("Failed to update launch at login: \(error)")
            }
        }
    }
}
