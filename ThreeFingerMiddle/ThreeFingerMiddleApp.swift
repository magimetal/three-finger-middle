import SwiftUI
import ServiceManagement

@main
struct ThreeFingerMiddleApp: App {
    @StateObject private var appState = AppState.shared

    var body: some Scene {
        MenuBarExtra {
            MenuBarView()
                .environmentObject(appState)
        } label: {
            Image(systemName: appState.isEnabled ? "hand.tap.fill" : "hand.tap")
        }
        .menuBarExtraStyle(.window)
    }
}

class AppState: ObservableObject {
    static let shared = AppState()

    @AppStorage("isEnabled") var isEnabled: Bool = false {
        didSet {
            if isEnabled {
                startListening()
            } else {
                stopListening()
            }
        }
    }

    @Published var hasAccessibilityPermission: Bool = false

    private let multitouchManager = MultitouchManager.shared
    private let gestureDetector = GestureDetector()
    private let middleClickEmitter = MiddleClickEmitter()

    private init() {
        checkAccessibilityPermission()

        // Set up gesture detection callback
        gestureDetector.onThreeFingerTap = { [weak self] in
            self?.middleClickEmitter.emitMiddleClick()
        }

        // Connect multitouch to gesture detector
        multitouchManager.onTouchFrame = { [weak self] touches in
            self?.gestureDetector.processTouches(touches)
        }

        // Start if was enabled
        if isEnabled && hasAccessibilityPermission {
            startListening()
        }
    }

    func checkAccessibilityPermission() {
        hasAccessibilityPermission = PermissionManager.checkAccessibility()
    }

    func requestAccessibilityPermission() {
        PermissionManager.requestAccessibility()
        // Check again after a delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            self?.checkAccessibilityPermission()
        }
    }

    private func startListening() {
        guard hasAccessibilityPermission else {
            requestAccessibilityPermission()
            return
        }
        multitouchManager.start()
    }

    private func stopListening() {
        multitouchManager.stop()
    }
}
