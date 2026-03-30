# VoiceInput Architecture

## System Design

### 1. Event Flow
```
Fn Key Press (CGEvent tap)
  ↓
FnKeyMonitor detects keyDown
  ↓
AppDelegate.handleFnKeyDown()
  ├─ AudioRecorder.startRecording()
  ├─ OverlayWindow.show() with animation
  └─ Subscribe to AudioRecorder.$rmsLevel
       ↓
       WaveformView updates bars in real-time
  ↓
Fn Key Release
  ↓
AppDelegate.handleFnKeyUp()
  ├─ AudioRecorder.stopRecording()
  ├─ SpeechRecognizer.recognize()
  │   └─ Returns transcribed text
  ├─ [Optional] LLMRefiner.refine(text)
  │   └─ Returns corrected text
  └─ TextInjector.inject(text)
       ├─ Save clipboard
       ├─ Detect input method (CJK?)
       ├─ Switch to ABC if needed
       ├─ Paste via Cmd+V
       ├─ Restore input method
       └─ Restore clipboard
```

### 2. Module Responsibilities

| Module | Purpose | Key Dependencies |
|--------|---------|------------------|
| **FnKeyMonitor** | Global Fn key detection via CGEvent tap | Carbon framework |
| **AudioRecorder** | Capture audio, compute RMS level | AVFoundation |
| **SpeechRecognizer** | Stream audio to Apple Speech framework | Speech framework |
| **WaveformView** | Render 5 bars with RMS-driven animation | CoreAnimation |
| **OverlayWindow** | Floating NSPanel with waveform + text | AppKit |
| **TextInjector** | Clipboard injection + input method switching | Carbon (TIS) |
| **LLMRefiner** | Call OpenAI-compatible API for error correction | Foundation (URLSession) |
| **SettingsWindowController** | UI for LLM configuration | AppKit |
| **AppDelegate** | Coordinate all modules, menu bar UI | All above |

### 3. Data Flow

**RMS Level (Real-time):**
```
AudioRecorder (AVAudioEngine tap)
  → Calculate RMS per buffer
  → @Published var rmsLevel: Float
    → AppDelegate subscribes via Combine
      → OverlayWindow.updateWaveform(rms)
        → WaveformView.updateRMS(rms)
          → CVDisplayLink callback updates bar heights
```

**Text Flow (On Fn Release):**
```
SpeechRecognizer.recognize()
  → Returns transcribed text
    → [If LLM enabled] LLMRefiner.refine(text)
      → Returns corrected text
    → TextInjector.inject(text)
      → Clipboard + Cmd+V
```

### 4. Key Technical Decisions

1. **Fn Key Monitoring**: CGEvent tap (global, suppresses event)
   - Alternative: IOKit (more complex, lower-level)
   - Chosen for simplicity and macOS API availability

2. **Audio Recording**: AVAudioEngine with installTap
   - Alternative: AVAudioRecorder (simpler but no real-time RMS)
   - Chosen for real-time RMS calculation

3. **Speech Recognition**: Apple Speech framework
   - Alternative: Whisper API (requires network)
   - Chosen for offline, low-latency recognition

4. **Text Injection**: Clipboard + Cmd+V
   - Alternative: Accessibility API (requires more permissions)
   - Chosen for simplicity and broad app compatibility

5. **Input Method Switching**: TIS (Text Input Services)
   - Alternative: Accessibility API
   - Chosen for direct input source control

6. **Waveform Animation**: CVDisplayLink
   - Alternative: Timer (less precise)
   - Chosen for smooth 60fps animation

### 5. Permission Requirements

| Permission | Used By | Why |
|-----------|---------|-----|
| Microphone | AudioRecorder | Audio input |
| Accessibility | FnKeyMonitor, TextInjector | Fn key tap, text injection |
| Speech Recognition | SpeechRecognizer | Speech framework (optional) |

### 6. Configuration Storage

All settings stored in UserDefaults:
- `VoiceInput.selectedLanguage` (default: "zh-CN")
- `VoiceInput.llmEnabled` (default: false)
- `VoiceInput.llmBaseURL` (default: "https://api.openai.com/v1")
- `VoiceInput.llmAPIKey` (user-provided)
- `VoiceInput.llmModel` (default: "gpt-4o-mini")

### 7. Error Handling

- **Audio Recording Fails**: Silent fallback, show error in overlay
- **Speech Recognition Fails**: Return empty string, skip injection
- **LLM API Fails**: Use original text, show status in overlay
- **Text Injection Fails**: Log error, user can retry
- **Input Method Switch Fails**: Proceed without switching (may fail on CJK)

### 8. Performance Considerations

- **RMS Calculation**: O(n) per buffer, 4096 samples @ 44.1kHz = ~90ms
- **Waveform Animation**: 60fps via CVDisplayLink, 5 bars = minimal overhead
- **Speech Recognition**: Streaming, no blocking
- **LLM Refinement**: Async URLSession, non-blocking
- **Text Injection**: ~200ms total (clipboard + Cmd+V + restore)

### 9. Known Limitations

1. **Fn Key Suppression**: May not work on all keyboard layouts
2. **CJK Input Method Detection**: Relies on TIS language tags
3. **Text Injection**: Some apps block clipboard access
4. **LLM Refinement**: Requires valid API credentials and network
5. **Waveform Animation**: Requires CVDisplayLink support (all modern macOS)
