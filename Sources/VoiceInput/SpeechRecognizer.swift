import Speech
import AVFoundation

class SpeechRecognizer {
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    private var currentLanguage: String
    private var completionHandler: ((String) -> Void)?

    init() {
        currentLanguage = UserDefaults.standard.string(forKey: UserDefaultsKeys.selectedLanguage) ?? UserDefaultsKeys.defaultLanguage
        setupSpeechRecognizer()
        requestMicrophonePermission()
    }

    private func setupSpeechRecognizer() {
        let locale = Locale(identifier: currentLanguage)
        speechRecognizer = SFSpeechRecognizer(locale: locale)
    }

    func setLanguage(_ language: String) {
        currentLanguage = language
        setupSpeechRecognizer()
    }

    private func requestMicrophonePermission() {
        SFSpeechRecognizer.requestAuthorization { _ in }
    }

    func recognize(completion: @escaping (String) -> Void) {
        guard let speechRecognizer = speechRecognizer, speechRecognizer.isAvailable else {
            completion("")
            return
        }

        // Cancel previous task if any
        recognitionTask?.cancel()
        recognitionRequest = nil

        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else {
            completion("")
            return
        }

        recognitionRequest.shouldReportPartialResults = true

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)!

        inputNode.installTap(onBus: 0, bufferSize: 4096, format: recordingFormat) { buffer, _ in
            recognitionRequest.append(buffer)
        }

        audioEngine.prepare()
        try? audioEngine.start()

        self.completionHandler = completion

        recognitionTask = speechRecognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            var isFinal = false

            if let result = result {
                isFinal = result.isFinal
                let transcription = result.bestTranscription.formattedString

                if isFinal {
                    self?.stopRecognition()
                    completion(transcription)
                }
            }

            if error != nil {
                self?.stopRecognition()
                completion("")
            }
        }
    }

    func stopRecognition() {
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        try? audioEngine.stop()
        recognitionTask?.cancel()
    }
}
