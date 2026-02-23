import Foundation
@preconcurrency import AVFoundation
import Vision
import SwiftUI
import UIKit
import PhotosUI

@MainActor
final class ScannerViewModel: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate {
    
    let captureSession = AVCaptureSession()
    private let videoOutput = AVCaptureVideoDataOutput()
    private let queue = DispatchQueue(label: "videoQueue", qos: .userInteractive)
    
    // Dependencies
    private let ocrEngine = OCREngine()
    let storage = StorageManager.shared
    
    // State
    @Published var isScanning = true
    @Published var isAuthorized = false
    @Published var latestText = ""
    @Published var currentMatches: [IngredientMatch] = []
    
    override init() {
        super.init()
        checkPermissions()
    }
    
    private func checkPermissions() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            isAuthorized = true
            setupSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                Task { @MainActor in
                    self?.isAuthorized = granted
                    if granted {
                        self?.setupSession()
                    }
                }
            }
        default:
            isAuthorized = false
        }
    }
    
    private func setupSession() {
        captureSession.beginConfiguration()
        
        guard let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let videoInput = try? AVCaptureDeviceInput(device: videoDevice),
              captureSession.canAddInput(videoInput) else {
            captureSession.commitConfiguration()
            return
        }
        
        captureSession.addInput(videoInput)
        
        if captureSession.canAddOutput(videoOutput) {
            videoOutput.setSampleBufferDelegate(self, queue: queue)
            // Ensure format works with Vision
            videoOutput.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA)]
            captureSession.addOutput(videoOutput)
        }
        
        captureSession.commitConfiguration()
        startSession()
    }
    
    // Use Dispatch queue to push blocking hardware calls to background without Sendable warnings
    private func startSession() {
        // By pulling captureSession into a local variable *inside* the MainActor context,
        // we can safely pass this reference into the background queue.
        let session = self.captureSession
        queue.async {
            session.startRunning()
        }
    }
    
    func stopSession() {
        let session = self.captureSession
        queue.async {
            session.stopRunning()
        }
    }
    
    /// Freezes the current scan and saves the result to product memory
    func saveScanAsProduct(name: String) {
        isScanning = false
        
        let product = ScannedProduct(
            name: name,
            rawIngredientList: latestText,
            matches: currentMatches,
            timestamp: Date()
        )
        storage.saveScan(product)
    }
    
    func resumeScanning() {
        latestText = ""
        currentMatches = []
        isScanning = true
        startSession()
    }
    
    // Process picked image
    func processPickedImage(imageData: Data) {
        guard let uiImage = UIImage(data: imageData), let cgImage = uiImage.cgImage else { return }
        stopSession() // Pause live camera
        isScanning = true
        latestText = "Processing uploaded image..."
        currentMatches = []
        
        Task {
            do {
                let text = try await ocrEngine.process(image: cgImage)
                await MainActor.run {
                    self.latestText = text
                    if !text.isEmpty {
                        self.currentMatches = IngredientParser.parse(rawText: text, against: self.storage.profile)
                    }
                    self.isScanning = false
                }
            } catch {
                await MainActor.run {
                    self.latestText = "Failed to process image."
                    self.isScanning = false
                }
            }
        }
    }
    
    // MARK: - Delegate
    
    nonisolated func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        
        // Ensure we only process when actively scanning
        Task { @MainActor in
            guard isScanning else { return }
        }
        
        // We use VisionKit through our OCREngine
        let requestHandler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .right, options: [:])
        let request = VNRecognizeTextRequest { [weak self] request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation], error == nil else { return }
            
            let topCandidates = observations.compactMap { $0.topCandidates(1).first?.string }
            let fullText = topCandidates.joined(separator: " ")
            
            Task { @MainActor [weak self] in
                guard let self = self, self.isScanning else { return }
                // Avoid too frequent UI updates by only updating if text really changed
                if self.latestText != fullText && !fullText.isEmpty {
                    self.latestText = fullText
                    self.currentMatches = IngredientParser.parse(rawText: fullText, against: self.storage.profile)
                }
            }
        }
        
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        
        try? requestHandler.perform([request])
    }
}
