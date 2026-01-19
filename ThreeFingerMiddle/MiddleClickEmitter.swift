import Foundation
import CoreGraphics
import AppKit

/// Emits middle mouse button click events
class MiddleClickEmitter {

    /// Emit a middle-click at the current cursor position
    func emitMiddleClick() {
        let mouseLocation = NSEvent.mouseLocation

        // Convert from screen coordinates (origin at bottom-left) to CG coordinates (origin at top-left)
        guard let screen = NSScreen.main else { return }
        let cgPoint = CGPoint(
            x: mouseLocation.x,
            y: screen.frame.height - mouseLocation.y
        )

        // Create and post middle mouse down event
        guard let downEvent = CGEvent(
            mouseEventSource: nil,
            mouseType: .otherMouseDown,
            mouseCursorPosition: cgPoint,
            mouseButton: .center
        ) else {
            print("Failed to create middle mouse down event")
            return
        }

        // Set the button number explicitly (button 2 = middle)
        downEvent.setIntegerValueField(.mouseEventButtonNumber, value: 2)
        downEvent.post(tap: .cghidEventTap)

        // Small delay between down and up for reliability
        usleep(10000) // 10ms

        // Create and post middle mouse up event
        guard let upEvent = CGEvent(
            mouseEventSource: nil,
            mouseType: .otherMouseUp,
            mouseCursorPosition: cgPoint,
            mouseButton: .center
        ) else {
            print("Failed to create middle mouse up event")
            return
        }

        upEvent.setIntegerValueField(.mouseEventButtonNumber, value: 2)
        upEvent.post(tap: .cghidEventTap)

        print("Middle-click emitted at (\(Int(cgPoint.x)), \(Int(cgPoint.y)))")
    }
}
