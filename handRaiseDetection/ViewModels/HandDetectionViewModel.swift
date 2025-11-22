//
//  HandDetectionViewModel.swift
//  handRaiseDetection
//
//  Created by Akash Yadav on 19/11/25.
//


import Foundation
import AVFoundation
import Combine

final class HandDetectionViewModel: ObservableObject {

    @Published var statusText: String = "No hand detected"
    @Published var isDetectionEnabled: Bool = true

    // for overlay
    @Published var landmarks: [LandmarkPoint] = []

    private let cameraManager = CameraManager()
    private let detectionModel = HandDetectionModel()

    private let speechSynthesizer = AVSpeechSynthesizer()
    private var lastSpokenAt: Date?
    private let speechCooldown: TimeInterval = 3.0

    private var lastStatus: HandStatus = .none

    init() {
        cameraManager.delegate = self
        cameraManager.configureSession()
        configureAudioSession()
    }

    // MARK: - Camera control

    func start() {
        cameraManager.start()
    }

    func stop() {
        cameraManager.stop()
        lastStatus = .none
    }

    func getSession() -> AVCaptureSession {
        return cameraManager.getSession()
    }

    // MARK: - Audio session

    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .default, options: [])
            try session.setActive(true)
        } catch {
            print("Audio session error: \(error)")
        }
    }

    // MARK: - Speech

    private func speak(_ text: String) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.48
        speechSynthesizer.speak(utterance)
    }

    private func handleDetectedStatus(_ status: HandStatus, landmarks: [LandmarkPoint]) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }

            // update overlay points
            self.landmarks = landmarks

            // update label text
            self.statusText = status.rawValue

            // edge detection: speak only on transition
            let wasRaisedBefore = (self.lastStatus == .leftRaised ||
                                   self.lastStatus == .rightRaised ||
                                   self.lastStatus == .bothRaised)
            let isRaisedNow = (status == .leftRaised ||
                               status == .rightRaised ||
                               status == .bothRaised)
            self.lastStatus = status

            guard isRaisedNow,
                  !wasRaisedBefore,
                  self.isDetectionEnabled else { return }

            // optional cooldown
            let now = Date()
            if let last = self.lastSpokenAt,
               now.timeIntervalSince(last) < self.speechCooldown {
                return
            }
            self.lastSpokenAt = now

            // customize message per side
            let message: String
            switch status {
            case .leftRaised:
                message = "Left hand detected, how can I help you?"
            case .rightRaised:
                message = "Right hand detected, how can I help you?"
            case .bothRaised:
                message = "Both hands detected, how can I help you?"
            case .none:
                return
            }

            self.speak(message)
        }
    }
}

// MARK: - CameraManagerDelegate

extension HandDetectionViewModel: CameraManagerDelegate {
    func cameraManager(_ manager: CameraManager, didOutput sampleBuffer: CMSampleBuffer) {
        guard isDetectionEnabled else { return }

        detectionModel.processSampleBuffer(sampleBuffer) { [weak self] status, landmarks in
            self?.handleDetectedStatus(status, landmarks: landmarks)
        }
    }
}
