//
//  LandmarkPoint.swift
//  handRaiseDetection
//
//  Created by Akash Yadav on 20/11/25.
//

import CoreGraphics
import MLKitPoseDetection

struct LandmarkPoint {
    let type: PoseLandmarkType
    let x: CGFloat
    let y: CGFloat
}
