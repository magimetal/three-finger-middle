#ifndef MultitouchBridge_h
#define MultitouchBridge_h

#import <Foundation/Foundation.h>

// MultitouchSupport.framework private API declarations
// This framework provides access to raw trackpad multitouch data

typedef void *MTDeviceRef;

// Touch state constants
typedef enum {
    MTTouchStateNotTracking = 0,
    MTTouchStateStartInRange = 1,
    MTTouchStateHoverInRange = 2,
    MTTouchStateMakeTouch = 3,
    MTTouchStateTouching = 4,
    MTTouchStateBreakTouch = 5,
    MTTouchStateLingerInRange = 6,
    MTTouchStateOutOfRange = 7
} MTTouchState;

// Finger/touch data structure
typedef struct {
    int frame;
    double timestamp;
    int identifier;
    MTTouchState state;
    int unknown1;
    int unknown2;
    float normalizedX;      // 0.0 - 1.0, left to right
    float normalizedY;      // 0.0 - 1.0, bottom to top
    float unknown3;
    float unknown4;
    float size;
    int unknown5;
    float unknown6;
    float unknown7;
    float unknown8;
    float positionX;        // Absolute position
    float positionY;        // Absolute position
    float velocityX;
    float velocityY;
    int unknown9;
    int unknown10;
    float unknown11;
} MTTouch;

// Callback function type
typedef int (*MTContactCallbackFunction)(int device, MTTouch *touches, int numTouches, double timestamp, int frame);

// Device management functions
MTDeviceRef MTDeviceCreateDefault(void);
CFArrayRef MTDeviceCreateList(void);
void MTDeviceRelease(MTDeviceRef device);

// Start/stop tracking
void MTDeviceStart(MTDeviceRef device, int mode);
void MTDeviceStop(MTDeviceRef device);

// Callback registration
void MTRegisterContactFrameCallback(MTDeviceRef device, MTContactCallbackFunction callback);
void MTUnregisterContactFrameCallback(MTDeviceRef device, MTContactCallbackFunction callback);

#endif /* MultitouchBridge_h */
