//
//  ARRecordingManager.swift
//  arsynth-view-ios
//
//  SCNRecorder-based capture: records the AR scene directly from the Metal
//  render pipeline, excluding all SwiftUI overlays, with microphone audio.
//

import Foundation
import SCNRecorder
import AVFoundation

protocol ARRecordingManagerDelegate: AnyObject {
    func recordingDidStart()
    func recordingDidStop(outputURL: URL)
    func recordingDidFail(error: Error)
    func recordingTimeDidUpdate(seconds: Int)
}

class ARRecordingManager: NSObject {

    weak var delegate: ARRecordingManagerDelegate?

    private var isRecording = false
    private var recordingTimer: Timer?
    private var recordingSeconds: Int = 0

    // MARK: - Public API

    func startRecording() {
        guard !isRecording else { return }
        guard let arSCNView = ARViewIndicator.arView?.arView else {
            delegate?.recordingDidFail(error: ARRecordingError.viewNotAvailable)
            return
        }

        do {
            try arSCNView.startVideoRecording()
            isRecording = true
            delegate?.recordingDidStart()

            recordingSeconds = 0
            recordingTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
                guard let self = self else { return }
                self.recordingSeconds += 1
                self.delegate?.recordingTimeDidUpdate(seconds: self.recordingSeconds)
            }
        } catch {
            delegate?.recordingDidFail(error: error)
        }
    }

    func stopRecording() {
        guard isRecording else { return }
        isRecording = false

        recordingTimer?.invalidate()
        recordingTimer = nil

        guard let arSCNView = ARViewIndicator.arView?.arView else { return }

        arSCNView.finishVideoRecording { [weak self] videoRecording in
            DispatchQueue.main.async {
                self?.delegate?.recordingDidStop(outputURL: videoRecording.url)
            }
        }
    }
}

// MARK: - Errors

enum ARRecordingError: Error, LocalizedError {
    case viewNotAvailable

    var errorDescription: String? {
        switch self {
        case .viewNotAvailable:
            return "AR view is not available"
        }
    }
}
