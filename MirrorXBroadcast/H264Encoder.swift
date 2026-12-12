import Foundation
import VideoToolbox
import CoreMedia
import CoreVideo

final class H264Encoder {
    private var session: VTCompressionSession?
    private let startCode: [UInt8] = [0x00, 0x00, 0x00, 0x01]

    let width: Int32
    let height: Int32
    var onEncodedData: ((Data) -> Void)?

    init?(width: Int32, height: Int32, fps: Int, bitrateMbps: Double) {
        self.width = width
        self.height = height

        var createdSession: VTCompressionSession?
        let refCon = Unmanaged.passUnretained(self).toOpaque()

        let status = VTCompressionSessionCreate(
            allocator: kCFAllocatorDefault,
            width: width,
            height: height,
            codecType: kCMVideoCodecType_H264,
            encoderSpecification: nil,
            imageBufferAttributes: nil,
            compressedDataAllocator: nil,
            outputCallback: h264OutputCallback,
            refcon: refCon,
            compressionSessionOut: &createdSession
        )

        guard status == noErr, let session = createdSession else {
            return nil
        }

        self.session = session

        let bitrate = Int(bitrateMbps * 1_000_000)
        VTSessionSetProperty(session, key: kVTCompressionPropertyKey_RealTime, value: kCFBooleanTrue)
        VTSessionSetProperty(session, key: kVTCompressionPropertyKey_ProfileLevel, value: kVTProfileLevel_H264_Baseline_AutoLevel)
        VTSessionSetProperty(session, key: kVTCompressionPropertyKey_AllowFrameReordering, value: kCFBooleanFalse)
        VTSessionSetProperty(session, key: kVTCompressionPropertyKey_ExpectedFrameRate, value: NSNumber(value: fps))
        VTSessionSetProperty(session, key: kVTCompressionPropertyKey_MaxKeyFrameInterval, value: NSNumber(value: fps * 2))
        VTSessionSetProperty(session, key: kVTCompressionPropertyKey_AverageBitRate, value: NSNumber(value: bitrate))
        VTSessionSetProperty(session, key: kVTCompressionPropertyKey_H264EntropyMode, value: kVTH264EntropyMode_CAVLC)

        VTCompressionSessionPrepareToEncodeFrames(session)
    }

    func encode(pixelBuffer: CVPixelBuffer, presentationTimeStamp: CMTime, duration: CMTime) {
        guard let session = session else { return }
        VTCompressionSessionEncodeFrame(
            session,
            imageBuffer: pixelBuffer,
            presentationTimeStamp: presentationTimeStamp,
            duration: duration,
            frameProperties: nil,
            sourceFrameRefcon: nil,
            infoFlagsOut: nil
        )
    }

    func invalidate() {
        guard let session = session else { return }
        VTCompressionSessionCompleteFrames(session, untilPresentationTimeStamp: .invalid)
        VTCompressionSessionInvalidate(session)
        self.session = nil
    }

    fileprivate func handleEncodedSampleBuffer(_ sampleBuffer: CMSampleBuffer) {
        guard CMSampleBufferDataIsReady(sampleBuffer) else { return }

        var isKeyFrame = true
        if let attachments = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, createIfNecessary: false),
           CFArrayGetCount(attachments) > 0 {
            let rawDict = CFArrayGetValueAtIndex(attachments, 0)
            let dict = unsafeBitCast(rawDict, to: CFDictionary.self)
            let notSyncKey = Unmanaged.passUnretained(kCMSampleAttachmentKey_NotSync).toOpaque()
            if CFDictionaryContainsKey(dict, notSyncKey) {
                isKeyFrame = false
            }
        }

        var output = Data()

        if isKeyFrame, let formatDesc = CMSampleBufferGetFormatDescription(sampleBuffer) {
            var spsPtr: UnsafePointer<UInt8>?
            var spsSize: Int = 0
            var spsCount: Int = 0
            var ppsPtr: UnsafePointer<UInt8>?
            var ppsSize: Int = 0
            var ppsCount: Int = 0

            let spsStatus = CMVideoFormatDescriptionGetH264ParameterSetAtIndex(
                formatDesc,
                parameterSetIndex: 0,
                parameterSetPointerOut: &spsPtr,
                parameterSetSizeOut: &spsSize,
                parameterSetCountOut: &spsCount,
                nalUnitHeaderLengthOut: nil
            )

            let ppsStatus = CMVideoFormatDescriptionGetH264ParameterSetAtIndex(
                formatDesc,
                parameterSetIndex: 1,
                parameterSetPointerOut: &ppsPtr,
                parameterSetSizeOut: &ppsSize,
                parameterSetCountOut: &ppsCount,
                nalUnitHeaderLengthOut: nil
            )

            if spsStatus == noErr, ppsStatus == noErr, let sps = spsPtr, let pps = ppsPtr {
                output.append(contentsOf: startCode)
                output.append(sps, count: spsSize)
                output.append(contentsOf: startCode)
                output.append(pps, count: ppsSize)
            }
        }

        guard let blockBuffer = CMSampleBufferGetDataBuffer(sampleBuffer) else { return }
        var totalLength: Int = 0
        var dataPointer: UnsafeMutablePointer<Int8>?
        let status = CMBlockBufferGetDataPointer(
            blockBuffer,
            atOffset: 0,
            lengthAtOffsetOut: nil,
            totalLengthOut: &totalLength,
            dataPointerOut: &dataPointer
        )

        guard status == kCMBlockBufferNoErr, let basePtr = dataPointer else { return }

        var offset = 0
        let headerLength = 4
        while offset + headerLength <= totalLength {
            var naluLength: UInt32 = 0
            memcpy(&naluLength, basePtr.advanced(by: offset), headerLength)
            naluLength = CFSwapInt32BigToHost(naluLength)
            offset += headerLength

            let naluLenInt = Int(naluLength)
            guard naluLenInt > 0, offset + naluLenInt <= totalLength else { break }

            output.append(contentsOf: startCode)
            let naluPtr = UnsafeRawPointer(basePtr.advanced(by: offset)).assumingMemoryBound(to: UInt8.self)
            output.append(naluPtr, count: naluLenInt)
            offset += naluLenInt
        }

        if !output.isEmpty {
            onEncodedData?(output)
        }
    }
}

private let h264OutputCallback: VTCompressionOutputCallback = { refCon, _, status, _, sampleBuffer in
    guard status == noErr, let refCon = refCon, let sampleBuffer = sampleBuffer else { return }
    let encoder = Unmanaged<H264Encoder>.fromOpaque(refCon).takeUnretainedValue()
    encoder.handleEncodedSampleBuffer(sampleBuffer)
}
