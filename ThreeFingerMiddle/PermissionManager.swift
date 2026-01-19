import Foundation
import ApplicationServices

/// Manages Accessibility permission checking and requesting
struct PermissionManager {

    /// Check if the app has Accessibility permission
    static func checkAccessibility() -> Bool {
        return AXIsProcessTrusted()
    }

    /// Request Accessibility permission (opens System Settings)
    static func requestAccessibility() {
        // This will prompt the user to grant accessibility access
        // and open System Settings if not already granted
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)
    }
}
