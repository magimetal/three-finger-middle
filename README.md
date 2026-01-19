# Three-Finger Middle

A macOS menu bar app that converts three-finger trackpad taps into middle-click (mouse button 3) events.

## Features

- **Three-finger tap → Middle-click**: Tap with three fingers on your trackpad to trigger a middle mouse button click
- **Menu bar only**: Runs silently in the menu bar with no dock icon
- **Toggle on/off**: Enable or disable the gesture anytime from the menu bar
- **Launch at login**: Optional auto-start when you log in
- **Native macOS**: Built with SwiftUI for macOS 13+

## Use Cases

- Open links in new browser tabs (Safari, Chrome, Firefox)
- Close browser tabs by clicking on them
- Open folders in new Finder tabs
- Paste in terminal (if configured)
- Any app that responds to middle-click

## Requirements

- macOS 13.0 (Ventura) or later
- Apple Silicon or Intel Mac
- Accessibility permission (required for generating mouse events)

## Installation

### From Source

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd ThreeFingerMiddle
   ```

2. Build the app:
   ```bash
   ./build-app.sh
   ```

3. Move to Applications:
   ```bash
   cp -r ThreeFingerMiddle.app /Applications/
   ```

4. Launch the app:
   ```bash
   open /Applications/ThreeFingerMiddle.app
   ```

### First Run

1. Click the hand icon (🤚) in your menu bar
2. Click **"Grant Permission"** to open System Settings
3. Enable **ThreeFingerMiddle** in Privacy & Security → Accessibility
4. Return to the app and toggle **"Enable"** on

## Usage

| Action | Result |
|--------|--------|
| Three-finger tap | Middle-click at cursor position |
| Click menu bar icon | Open settings dropdown |
| Toggle "Enable" | Turn gesture detection on/off |
| Toggle "Launch at Login" | Auto-start with macOS |
| Click "Quit" | Exit the app |

## How It Works

### Gesture Detection

The app uses Apple's private `MultitouchSupport.framework` to access raw trackpad touch data. This is the only way to detect multi-finger gestures at the system level.

A valid three-finger tap requires:
- Exactly 3 fingers touching simultaneously
- All fingers release within 150ms
- Minimal movement during contact (< 2% of trackpad surface)

### Middle-Click Emission

When a tap is detected, the app uses `CGEvent` to post:
1. `otherMouseDown` (button 2) at the current cursor position
2. Brief delay (10ms)
3. `otherMouseUp` (button 2)

This is indistinguishable from a physical middle mouse button click.

## Project Structure

```
ThreeFingerMiddle/
├── Package.swift                 # Swift Package Manager config
├── build-app.sh                  # Build and package script
├── ThreeFingerMiddle.app/        # Built application
└── ThreeFingerMiddle/
    ├── ThreeFingerMiddleApp.swift    # App entry point
    ├── MenuBarView.swift             # Menu bar UI
    ├── MultitouchBridge.h            # C bridging header
    ├── MultitouchManager.swift       # Trackpad touch handling
    ├── GestureDetector.swift         # Tap pattern recognition
    ├── MiddleClickEmitter.swift      # Mouse event generation
    ├── LaunchAtLoginManager.swift    # SMAppService wrapper
    ├── PermissionManager.swift       # Accessibility permissions
    ├── Info.plist                    # App configuration
    └── ThreeFingerMiddle.entitlements
```

## Technical Details

### Private API Usage

This app uses `MultitouchSupport.framework`, a private Apple framework. This means:

- ❌ Cannot be distributed on the Mac App Store
- ⚠️ May break with future macOS updates
- ✅ Works on macOS 13, 14, and 15 (Ventura, Sonoma, Sequoia)
- ✅ Works on both Apple Silicon and Intel Macs

### Permissions Required

| Permission | Reason |
|------------|--------|
| Accessibility | Required to post synthetic mouse events |

The app will prompt you to grant Accessibility access on first run. Without this permission, the middle-click events cannot be generated.

### Build Requirements

- Swift 5.9+
- macOS 13.0+ SDK
- No Xcode required (builds with Swift Package Manager)

## Troubleshooting

### App doesn't appear in menu bar

- Check if the app is running: `ps aux | grep ThreeFingerMiddle`
- Try launching from Terminal: `open ThreeFingerMiddle.app`

### Three-finger tap not working

1. Ensure "Enable" is toggled on in the menu
2. Verify Accessibility permission is granted
3. Check the status indicator (green = active, gray = disabled)

### Gesture conflicts with system

macOS may have its own three-finger gestures configured. To avoid conflicts:
1. Open System Settings → Trackpad
2. Disable or change conflicting three-finger gestures

### Permission denied errors

If the app crashes or doesn't detect gestures:
1. Remove the app from Accessibility in System Settings
2. Re-add it and ensure the checkbox is enabled
3. Restart the app

## Development

### Building

```bash
# Debug build
swift build

# Release build
swift build -c release

# Build app bundle
./build-app.sh
```

### Modifying Gesture Parameters

Edit `GestureDetector.swift`:

```swift
private let tapDurationThreshold: TimeInterval = 0.15  // Max tap duration
private let movementThreshold: Float = 0.02            // Max movement (0-1)
private let requiredFingerCount = 3                    // Finger count
```

## License

MIT License - Feel free to use, modify, and distribute.

## Acknowledgments

- [MiddleDrag](https://github.com/NullPointerDepressiveDisorder/MiddleDrag) - Inspiration and reference implementation
- [OpenMultitouchSupport](https://github.com/Kyome22/OpenMultitouchSupport) - MultitouchSupport documentation
- [TripleTapMiddleClick](https://github.com/dave1010/TripleTapMiddleClick) - Similar project reference
