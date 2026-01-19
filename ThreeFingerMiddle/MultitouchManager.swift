import Foundation

/// Represents a single touch point from the trackpad
struct TouchPoint {
    let identifier: Int
    let state: Int
    let normalizedX: Float
    let normalizedY: Float
    let positionX: Float
    let positionY: Float
    let timestamp: Double

    var isActive: Bool {
        // States 3-4 are active touches (making touch, touching)
        return state >= 3 && state <= 4
    }
}

/// Manages multitouch trackpad input using MultitouchSupport.framework
class MultitouchManager {
    static let shared = MultitouchManager()

    var onTouchFrame: (([TouchPoint]) -> Void)?

    private var device: MTDeviceRef?
    private var isRunning = false

    private init() {}

    func start() {
        guard !isRunning else { return }

        device = MTDeviceCreateDefault()
        guard let device = device else {
            print("Failed to create multitouch device")
            return
        }

        // Store reference to self for callback
        MultitouchManager.currentInstance = self

        MTRegisterContactFrameCallback(device, multitouchCallback)
        MTDeviceStart(device, 0)
        isRunning = true

        print("Multitouch tracking started")
    }

    func stop() {
        guard isRunning, let device = device else { return }

        MTUnregisterContactFrameCallback(device, multitouchCallback)
        MTDeviceStop(device)
        MTDeviceRelease(device)

        self.device = nil
        isRunning = false
        MultitouchManager.currentInstance = nil

        print("Multitouch tracking stopped")
    }

    // Static reference for C callback
    fileprivate static var currentInstance: MultitouchManager?

    fileprivate func handleTouchFrame(touches: [TouchPoint]) {
        DispatchQueue.main.async { [weak self] in
            self?.onTouchFrame?(touches)
        }
    }
}

// C callback function - must be at file scope
private func multitouchCallback(device: Int32, touches: UnsafeMutablePointer<MTTouch>?, numTouches: Int32, timestamp: Double, frame: Int32) -> Int32 {
    guard let touches = touches, numTouches > 0 else { return 0 }

    var touchPoints: [TouchPoint] = []

    for i in 0..<Int(numTouches) {
        let touch = touches[i]
        let point = TouchPoint(
            identifier: Int(touch.identifier),
            state: Int(touch.state.rawValue),
            normalizedX: touch.normalizedX,
            normalizedY: touch.normalizedY,
            positionX: touch.positionX,
            positionY: touch.positionY,
            timestamp: timestamp
        )
        touchPoints.append(point)
    }

    MultitouchManager.currentInstance?.handleTouchFrame(touches: touchPoints)

    return 0
}
