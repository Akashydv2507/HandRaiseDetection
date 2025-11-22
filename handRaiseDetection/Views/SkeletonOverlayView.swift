//
//  SkeletonOverlayView.swift
//  handRaiseDetection
//
//  Created by Akash Yadav on 20/11/25.
//


import SwiftUI
import MLKitPoseDetection

struct SkeletonOverlayView: View {
    let landmarks: [LandmarkPoint]

    private func point(for type: PoseLandmarkType,
                       in proxy: GeometryProxy) -> CGPoint? {
        guard let lm = landmarks.first(where: { $0.type == type }) else { return nil }
        let x = lm.x * proxy.size.width
        let y = lm.y * proxy.size.height
        return CGPoint(x: x, y: y)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {

                // Bones (shoulder-elbow-wrist lines)
                Path { path in
                    if let ls = point(for: .leftShoulder, in: geo),
                       let le = point(for: .leftElbow, in: geo),
                       let lw = point(for: .leftWrist, in: geo) {
                        path.move(to: ls)
                        path.addLine(to: le)
                        path.addLine(to: lw)
                    }

                    if let rs = point(for: .rightShoulder, in: geo),
                       let re = point(for: .rightElbow, in: geo),
                       let rw = point(for: .rightWrist, in: geo) {
                        path.move(to: rs)
                        path.addLine(to: re)
                        path.addLine(to: rw)
                    }
                }
                .stroke(Color.green, lineWidth: 3)

                // Joints as circles
                ForEach(landmarks.indices, id: \.self) { idx in
                    let lm = landmarks[idx]
                    let x = lm.x * geo.size.width
                    let y = lm.y * geo.size.height

                    Circle()
                        .fill(Color.red)
                        .frame(width: 10, height: 10)
                        .position(x: x, y: y)
                }
            }
        }
        .allowsHitTesting(false)
    }
}
