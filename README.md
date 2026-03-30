# VoiceInput - macOS Menu Bar Voice Input Method

A macOS menu bar application that enables hands-free text input using speech recognition. Press and hold Fn key to record, release to transcribe and inject text into the active input field.

## Features

- **Fn Key Voice Recording**: Press Fn to start recording, release to transcribe
- **Real-time Waveform Animation**: Visual feedback with RMS-driven wave bars
- **Multi-language Support**: English, Simplified Chinese, Traditional Chinese, Japanese, Korean
- **LLM Refinement**: Optional OpenAI-compatible API integration for error correction
- **CJK Input Method Handling**: Automatic input source switching for Chinese/Japanese/Korean input methods
- **Menu Bar Only**: Runs as a menu bar app (LSUIElement), no Dock icon

## Requirements

- macOS 13+
- Swift 5.7+
- Microphone access permission
- Accessibility permission (for Fn key monitoring)

## Building

```bash
cd VoiceInput
make build          # Build the app
make install        # Install to ~/Applications
make run            # Build and run
make clean          # Clean build artifacts
```

## Project Structure

```
VoiceInput/
├── Sources/VoiceInput/
│   ├── main.swift                    # Entry point
│   ├── AppDelegate.swift             # Menu bar and event coordination
│   ├── FnKeyMonitor.swift            # Global Fn key monitoring via CGEvent tap
│   ├── AudioRecorder.swift           # AVAudioEngine recording + RMS calculation
│   ├── SpeechRecognizer.swift        # Apple Speech framework integration
│   ├── TextInjector.swift            # Clipboard + Cmd+V injection with input method switching
│   ├── LLMRefiner.swift              # OpenAI-compatible API for error correction
│   ├── OverlayWindow.swift           # NSPanel floating window
│   ├── WaveformView.swift            # RMS-driven waveform animation
│   ├── SettingsWindowController.swift # LLM configuration UI
│   ├── UserDefaultsKeys.swift        # Constants and configuration keys
│   └── Resources/
│       └── Info.plist
├── Package.swift                     # Swift Package Manager manifest
├── VoiceInput.entitlements          # App entitlements
├── Makefile                          # Build targets
└── build.sh                          # Alternative build script
```

## Usage

1. Launch the app: `~/Applications/VoiceInput.app`
2. Grant microphone and accessibility permissions when prompted
3. Press and hold Fn key to start recording
4. Speak clearly
5. Release Fn key to transcribe and inject text

## Configuration

### Language Selection
- Click menu bar icon → Language → Select desired language
- Default: Simplified Chinese (zh-CN)

### LLM Refinement (Optional)
- Click menu bar icon → LLM Refinement → Enable LLM Refinement
- Click Settings to configure:
  - API Base URL (default: https://api.openai.com/v1)
  - API Key
  - Model (default: gpt-4o-mini)
- Click "Test Connection" to verify settings

## Technical Details

### Fn Key Monitoring
- Uses `CGEvent.tapCreate` with global event tap
- Keycode 63 = Fn key
- Event suppression prevents emoji picker trigger

### Audio Processing
- `AVAudioEngine` with 4096-sample buffer tap
- RMS calculation: `sqrt(sum(x²)/n)`
- Smooth envelope: 40% attack, 15% release
- ±4% random jitter for organic feel

### Waveform Animation
- 5 bars with weights: [0.5, 0.8, 1.0, 0.75, 0.55]
- CVDisplayLink-driven 60fps updates
- Height = RMS × weight × jitter × maxHeight

### Text Injection
1. Save original clipboard
2. Detect current input source
3. If CJK input method: switch to ABC (US keyboard)
4. Write text to clipboard
5. Simulate Cmd+V keypress
6. Restore input method and clipboard

### LLM Refinement
- Conservative error correction only
- Fixes: Chinese homophones, misheard English terms, clear typos
- Preserves correct text unchanged
- System prompt prevents over-correction

## Permissions

The app requires:
- **Microphone**: For audio recording
- **Accessibility**: For Fn key monitoring and text injection

Grant these in System Settings → Privacy & Security.

## Troubleshooting

- **No sound input**: Check microphone permissions in System Settings
- **Fn key not working**: Grant Accessibility permission
- **Text not injecting**: Ensure target app has focus; some apps may block clipboard access
- **LLM not working**: Verify API credentials and network connectivity

## Notes

- The app runs as LSUIElement (menu bar only, no Dock icon)
- Floating window appears at screen bottom center during recording
- All settings stored in UserDefaults (~/Library/Preferences/com.user.VoiceInput.plist)
- Ad-hoc code signing used for local development
