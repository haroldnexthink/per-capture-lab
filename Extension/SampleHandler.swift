import ReplayKit
import Vision
import ImageIO

// Diagnostic only. No URLSession, network endpoint, credentials or answer engine.
final class SampleHandler: RPBroadcastSampleHandler {
    private let queue = DispatchQueue(label: "capture.local.vision")
    private let lock = NSLock()
    private var busy = false
    private var lastAnalysis = Date.distantPast
    private var report = CaptureReport(started: Date(), updated: Date(), frames: 0,
        analyzed: 0, width: 0, height: 0, rotation: 1, status: "Preparada", text: "")

    override func broadcastStarted(withSetupInfo setupInfo: [String : NSObject]?) {
        guard Storage.directory != nil else {
            finishBroadcastWithError(NSError(domain: "CaptureLab", code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Falta configurar el App Group en ambos targets."]))
            return
        }
        report.started = Date()
        report.status = "Capturando"
        save()
    }
    override func broadcastPaused() { queue.async { self.report.status = "Pausada"; self.save() } }
    override func broadcastResumed() { queue.async { self.report.status = "Capturando"; self.save() } }
    override func broadcastFinished() { queue.sync { report.status = "Finalizada"; save() } }

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer, with sampleBufferType: RPSampleBufferType) {
        guard sampleBufferType == .video, let buffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        lock.lock()
        guard !busy, Date().timeIntervalSince(lastAnalysis) >= 2 else { lock.unlock(); return }
        busy = true
        lastAnalysis = Date()
        lock.unlock()
        let raw = (CMGetAttachment(sampleBuffer, key: RPVideoSampleOrientationKey as CFString,
            attachmentModeOut: nil) as? NSNumber)?.uint32Value ?? 1
        queue.async {
            defer { self.lock.lock(); self.busy = false; self.lock.unlock() }
            self.report.frames += 1
            self.report.updated = Date()
            self.report.width = CVPixelBufferGetWidth(buffer)
            self.report.height = CVPixelBufferGetHeight(buffer)
            self.report.rotation = raw
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.recognitionLanguages = ["es-ES", "en-US"]
            request.usesLanguageCorrection = false
            do {
                try VNImageRequestHandler(cvPixelBuffer: buffer,
                    orientation: CGImagePropertyOrientation(rawValue: raw) ?? .up).perform([request])
                self.report.text = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
                self.report.analyzed += 1
                self.report.error = nil
            } catch { self.report.error = error.localizedDescription }
            self.save()
        }
    }
    private func save() {
        guard let url = Storage.report else { return }
        do { try JSONEncoder().encode(report).write(to: url, options: .atomic) }
        catch { NSLog("No se pudo guardar diagnóstico: %@", error.localizedDescription) }
    }
}
