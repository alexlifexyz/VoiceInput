import AVFoundation
import Combine

class AudioRecorder: NSObject, ObservableObject {
    @Published var rmsLevel: Float = 0

    private var audioEngine: AVAudioEngine?
    private var audioBuffer: AVAudioPCMBuffer?
    private var isRecording = false
    private var smoothedRMS: Float = 0
    private let attackFactor: Float = 0.4
    private let releaseFactor: Float = 0.15

    override init() {
        super.init()
        setupAudioEngine()
    }

    private func setupAudioEngine() {
        audioEngine = AVAudioEngine()
        let audioSession = AVAudioSession.sharedInstance()
        try? audioSession.setCategory(.record, mode: .default, options: [])
        try? audioSession.setActive(true, options: .notifyOthersOnDeactivation)
    }

    func startRecording() {
        guard let audioEngine = audioEngine else { return }

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)!

        audioBuffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 4096)

        inputNode.installTap(onBus: 0, bufferSize: 4096, format: format) { [weak self] buffer, _ in
            self?.processAudioBuffer(buffer)
        }

        try? audioEngine.start()
        isRecording = true
    }

    func stopRecording() {
        guard let audioEngine = audioEngine else { return }
        audioEngine.inputNode.removeTap(onBus: 0)
        try? audioEngine.stop()
        isRecording = false
        smoothedRMS = 0
        DispatchQueue.main.async {
            self.rmsLevel = 0
        }
    }

    private func processAudioBuffer(_ buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData else { return }
        let frameLength = Int(buffer.frameLength)

        var sumSquares: Float = 0
        for i in 0..<frameLength {
            let sample = channelData[0][i]
            sumSquares += sample * sample
        }

        let rms = sqrt(sumSquares / Float(frameLength))

        // Smooth envelope
        if rms > smoothedRMS {
            smoothedRMS = smoothedRMS + (rms - smoothedRMS) * attackFactor
        } else {
            smoothedRMS = smoothedRMS + (rms - smoothedRMS) * releaseFactor
        }

        // Add random jitter ±4%
        let jitter = Float.random(in: 0.96...1.04)
        let finalRMS = smoothedRMS * jitter

        DispatchQueue.main.async {
            self.rmsLevel = min(finalRMS, 1.0)
        }
    }

    func getAudioBuffer() -> AVAudioPCMBuffer? {
        return audioBuffer
    }
}
