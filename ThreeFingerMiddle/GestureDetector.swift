import Foundation

/// Detects three-finger tap gestures from raw touch data
class GestureDetector {
    /// Called when a valid three-finger tap is detected
    var onThreeFingerTap: (() -> Void)?

    // Configuration
    private let tapDurationThreshold: TimeInterval = 0.15  // Max time for a tap (150ms)
    private let movementThreshold: Float = 0.02            // Max normalized movement (2% of trackpad)
    private let requiredFingerCount = 3

    // State tracking
    private var touchStartTime: TimeInterval?
    private var initialPositions: [Int: (x: Float, y: Float)] = [:]
    private var peakFingerCount = 0
    private var lastTapTime: TimeInterval = 0
    private let debounceInterval: TimeInterval = 0.3       // Prevent double-triggers

    func processTouches(_ touches: [TouchPoint]) {
        let activeTouches = touches.filter { $0.isActive }
        let activeCount = activeTouches.count

        // Track peak finger count during this gesture
        if activeCount > peakFingerCount {
            peakFingerCount = activeCount
        }

        // Three fingers just made contact
        if activeCount == requiredFingerCount && touchStartTime == nil {
            touchStartTime = Date().timeIntervalSince1970
            initialPositions.removeAll()

            for touch in activeTouches {
                initialPositions[touch.identifier] = (touch.normalizedX, touch.normalizedY)
            }
        }

        // Check for excessive movement while touching
        if activeCount == requiredFingerCount, let _ = touchStartTime {
            for touch in activeTouches {
                if let initial = initialPositions[touch.identifier] {
                    let dx = abs(touch.normalizedX - initial.x)
                    let dy = abs(touch.normalizedY - initial.y)

                    if dx > movementThreshold || dy > movementThreshold {
                        // Too much movement - not a tap, it's a swipe or drag
                        resetState()
                        return
                    }
                }
            }
        }

        // All fingers released
        if activeCount == 0 && touchStartTime != nil {
            let now = Date().timeIntervalSince1970
            let duration = now - (touchStartTime ?? now)

            // Check if it was a valid tap
            if peakFingerCount == requiredFingerCount &&
               duration <= tapDurationThreshold &&
               (now - lastTapTime) > debounceInterval {

                lastTapTime = now

                // Valid three-finger tap detected!
                DispatchQueue.main.async { [weak self] in
                    self?.onThreeFingerTap?()
                }
            }

            resetState()
        }

        // Reset if we lose fingers unexpectedly (went from 3 to 1-2 without releasing all)
        if activeCount > 0 && activeCount < requiredFingerCount && peakFingerCount >= requiredFingerCount {
            // User is lifting fingers but not all at once - might be transitioning
            // Give a small grace period
        }
    }

    private func resetState() {
        touchStartTime = nil
        initialPositions.removeAll()
        peakFingerCount = 0
    }
}
