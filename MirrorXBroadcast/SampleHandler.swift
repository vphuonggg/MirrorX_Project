import ReplayKit
import CoreMedia
import CoreVideo

final class SampleHandler: RPBroadcastSampleHandler {
    private var config = StreamConfig.load()
    private let streamer = TCPStreamer()
    private var encoder: H264Encoder?
    private var lastFrameTime: CFAbsoluteTime = 0

    override func broadcastStarted(withSetupInfo setupInfo: [String: NSObject]?) {
        config = StreamConfig.load()
        streamer.start(host: config.host, port: config.port)
    }

    override func broadcastPaused() {}
    override func broadcastResumed() {}

    override func broadcastFinished() {
        encoder?.invalidate()
        encoder = nil
        streamer.stop()
    }

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer, with sampleBufferType: RPSampleBufferType) {
        guard sampleBufferType == .video else { return }

        autoreleasepool {
            let now = CFAbsoluteTimeGetCurrent()
            let minInterval = 1.0 / Double(max(15, config.fps))
            if now - lastFrameTime < (minInterval * 0.85) {
                return
            }
            lastFrameTime = now

            guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }

            let srcW = CVPixelBufferGetWidth(pixelBuffer)
            let srcH = CVPixelBufferGetHeight(pixelBuffer)
            let (targetW, targetH) = scaledDimensions(width: srcW, height: srcH, maxDim: config.maxDimension)

            if encoder == nil || encoder?.width != targetW || encoder?.height != targetH {
                encoder?.invalidate()
                let newEncoder = H264Encoder(
                    width: targetW,
                    height: targetH,
                    fps: config.fps,
                    bitrateMbps: config.bitrateMbps
                )
                newEncoder?.onEncodedData = { [weak self] data in
                    self?.streamer.send(data)
                }
                encoder = newEncoder
            }

            let pts = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)
            let duration = CMSampleBufferGetDuration(sampleBuffer)
            encoder?.encode(pixelBuffer: pixelBuffer, presentationTimeStamp: pts, duration: duration)
        }
    }

    private func scaledDimensions(width: Int, height: Int, maxDim: Int) -> (Int32, Int32) {
        let maxSide = max(width, height)
        guard maxSide > maxDim else {
            return (Int32(width & ~1), Int32(height & ~1))
        }
        let scale = Double(maxDim) / Double(maxSide)
        let w = max(2, Int(Double(width) * scale) & ~1)
        let h = max(2, Int(Double(height) * scale) & ~1)
        return (Int32(w), Int32(h))
    }
}
