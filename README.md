# Hand Raise Detection (iOS)

An iOS demo app that uses the device camera and Google ML Kit Pose Detection to detect when a user raises their hand.  
When a raised hand is detected, the app:

- Shows which hand is raised (left / right / both)
- Overlays a simple “skeleton” on the camera preview
- Speaks a voice prompt: *“Hand detected, how can I help you?”*

This project is implemented in **Swift**, using **SwiftUI**, **AVFoundation**, **ML Kit Pose Detection**, and **AVSpeechSynthesizer**.

---

## Features

### Core Requirements

- **Live camera preview**
  - Front camera feed displayed full-screen using `AVCaptureVideoPreviewLayer`.
- **Real-time pose / hand detection**
  - Frames from the camera are sent to **ML Kit Pose Detection**.
  - Detects whether a hand is raised based on the wrist vs. shoulder positions.
- **Voice response**
  - On a raised hand, the app uses `AVSpeechSynthesizer` to say:  
    *“Hand detected, how can I help you?”*

### Bonus Features

- **Skeleton / landmark overlay**
  - Draws key upper-body landmarks (shoulders, elbows, wrists) as red circles.
  - Draws green lines to connect joints (shoulder → elbow → wrist) for each arm.
  - Coordinates are normalized and correctly mirrored for the front camera.
- **Left / right / both hand classification**
  - Detects:
    - `Left hand raised`
    - `Right hand raised`
    - `Both hands raised`
  - Each case has an appropriate label and spoken message.

---

## Tech Stack

- **Language**: Swift
- **UI**: SwiftUI
- **Camera**: AVFoundation (`AVCaptureSession`, `AVCaptureVideoDataOutput`)
- **ML**: Google ML Kit – Pose Detection
- **Speech**: AVFoundation (`AVSpeechSynthesizer`)
- **Architecture**: MVVM + Services

---

## Requirements

- **Xcode**: 16.x (project created with Xcode 16+)
- **iOS**: 15.5 or later (deployment target can be adjusted)
- **Device**: *Real iOS device required*  
  (ML Kit and camera require a real device; simulator is not supported for this demo)
- **CocoaPods** (for dependency management)

---

## Installation & Setup

### 1. Clone or Download the Project

#### Clone via Git:
```bash
git clone <your-repo-url>.git
cd handRaiseDetection

