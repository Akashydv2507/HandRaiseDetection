//
//  HandDetectionModel.swift
//  handRaiseDetection
//
//  Created by Akash Yadav on 19/11/25.
//


import Foundation
import AVFoundation
import MLKitPoseDetection
import MLKitVision

final class HandDetectionModel {

    private let poseDetector: PoseDetector

    init() {
        let options = PoseDetectorOptions()
        options.detectorMode = .stream
        poseDetector = PoseDetector.poseDetector(options: options)
    }
    
    func processSampleBuffer(
        _ sampleBuffer: CMSampleBuffer,
        completion: @escaping (HandStatus, [LandmarkPoint]) -> Void
    ) {
        guard let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            completion(.none, [])
            return
        }

        let width  = CGFloat(CVPixelBufferGetWidth(imageBuffer))
        let height = CGFloat(CVPixelBufferGetHeight(imageBuffer))

        let visionImage = VisionImage(buffer: sampleBuffer)
        visionImage.orientation = .up

        poseDetector.process(visionImage) { poses, error in
            if let error = error {
                print("Pose detector error: \(error)")
                completion(.none, [])
                return
            }

            guard let pose = poses?.first else {
                completion(.none, [])
                return
            }

            //   landmarks for both arms
            let leftWrist     = pose.landmark(ofType: .leftWrist)
            let rightWrist    = pose.landmark(ofType: .rightWrist)
            let leftShoulder  = pose.landmark(ofType: .leftShoulder)
            let rightShoulder = pose.landmark(ofType: .rightShoulder)
            let leftElbow     = pose.landmark(ofType: .leftElbow)
            let rightElbow    = pose.landmark(ofType: .rightElbow)

            // build landmarks array for overlay
            var overlayPoints: [LandmarkPoint] = []

            func addPoint(_ lm: PoseLandmark, type: PoseLandmarkType) {
                let originalX = lm.position.x / width
                let mirroredX = 1.0 - originalX
                let ny = lm.position.y / height

                overlayPoints.append(
                    LandmarkPoint(type: type, x: CGFloat(mirroredX), y: ny)
                )
            }


            for (lm, type) in [
                (leftShoulder,  PoseLandmarkType.leftShoulder),
                (rightShoulder, PoseLandmarkType.rightShoulder),
                (leftElbow,     PoseLandmarkType.leftElbow),
                (rightElbow,    PoseLandmarkType.rightElbow),
                (leftWrist,     PoseLandmarkType.leftWrist),
                (rightWrist,    PoseLandmarkType.rightWrist)
            ] {
                if lm.inFrameLikelihood > 0.5 {
                    addPoint(lm, type: type)
                }
            }

            // decide which side(s) are raised
            var leftRaised  = false
            var rightRaised = false

            if leftWrist.inFrameLikelihood > 0.5 && leftShoulder.inFrameLikelihood > 0.5 {
                // smaller y is higher on screen
                if leftWrist.position.y < leftShoulder.position.y - 10 {
                    leftRaised = true
                }
            }

            if rightWrist.inFrameLikelihood > 0.5 && rightShoulder.inFrameLikelihood > 0.5 {
                if rightWrist.position.y < rightShoulder.position.y - 10 {
                    rightRaised = true
                }
            }

            let status: HandStatus
            switch (leftRaised, rightRaised) {
            case (false, false): status = .none
            case (true,  false): status = .leftRaised
            case (false, true):  status = .rightRaised
            case (true,  true):  status = .bothRaised
            }

            completion(status, overlayPoints)
        }
    }
}
