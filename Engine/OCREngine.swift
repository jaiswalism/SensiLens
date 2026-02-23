import Foundation
@preconcurrency import Vision
import CoreImage

@MainActor
final class OCREngine: ObservableObject {
    /// Holds the latest extracted text from the continuous scanning buffer.
    @Published var extractedText: String = ""
    @Published var isScanning: Bool = false
    
    init() {}
    
    // Create a new request for each Vision task cleanly
    private func createTextRequest(completion: @escaping (String) -> Void) -> VNRecognizeTextRequest {
        let request = VNRecognizeTextRequest { request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation], error == nil else { return }
            let topCandidates = observations.compactMap { $0.topCandidates(1).first?.string }
            completion(topCandidates.joined(separator: " "))
        }
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        return request
    }
    
    /// Processes a single pixel buffer from the camera feed.
    func process(pixelBuffer: CVPixelBuffer) {
        let requestHandler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, options: [:])
        
        let request = VNRecognizeTextRequest { [weak self] req, err in
            guard let obs = req.results as? [VNRecognizedTextObservation], err == nil else { return }
            let topCandidates = obs.compactMap { $0.topCandidates(1).first?.string }
            let fullText = topCandidates.joined(separator: " ")
            
            Task { @MainActor [weak self] in
                self?.extractedText = fullText
            }
        }
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        
        // Execute synchronously on the calling background queue from the camera delegate
        try? requestHandler.perform([request])
    }
    
    /// Alternative for scanning still images.
    func process(image: CGImage) async throws -> String {
        return try await withCheckedThrowingContinuation { continuation in
            Task.detached(priority: .userInitiated) {
                let requestHandler = VNImageRequestHandler(cgImage: image, options: [:])
                let request = VNRecognizeTextRequest { req, err in
                    if let err = err {
                        continuation.resume(throwing: err)
                        return
                    }
                    let obs = req.results as? [VNRecognizedTextObservation] ?? []
                    let topCandidates = obs.compactMap { $0.topCandidates(1).first?.string }
                    continuation.resume(returning: topCandidates.joined(separator: " "))
                }
                request.recognitionLevel = .accurate
                request.usesLanguageCorrection = true
                
                do {
                    try requestHandler.perform([request])
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}
