//
//  ContentView.swift
//  handRaiseDetection
//
//  Created by Akash Yadav on 19/11/25.
//



import SwiftUI

struct ContentView: View {

    @StateObject private var vm = HandDetectionViewModel()

    var body: some View {
        ZStack(alignment: .top) {

            // live camera
            CameraPreviewView(session: vm.getSession())
                .ignoresSafeArea()
                .onAppear { vm.start() }
                .onDisappear { vm.stop() }

            // skeleton overlay
            SkeletonOverlayView(landmarks: vm.landmarks)
                .ignoresSafeArea()

            // UI overlay
            VStack(spacing: 16) {
                HStack {
                    Text(vm.statusText)
                        .font(.headline)
                        .padding(10)
                        .background(Color.black.opacity(0.6))
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    Spacer()
                }
                .padding([.top, .horizontal], 16)

                Spacer()

                HStack {
                    Toggle(isOn: $vm.isDetectionEnabled) {
                        Text("Enable Detection")
                            .foregroundColor(.white)
                    }
                    .padding(12)
                    .background(Color.black.opacity(0.6))
                    .cornerRadius(12)

                    Spacer()
                }
                .padding([.horizontal, .bottom], 16)
            }
        }
    }
}
