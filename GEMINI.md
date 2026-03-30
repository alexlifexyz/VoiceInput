# Gemini Context for VoiceInput

## Project Summary
macOS menu bar voice input application. Press Fn to record, release to transcribe and inject text into active input field.

## Key Modules

### FnKeyMonitor.swift
- Global Fn key detection via CGEvent tap
- Keycode 63 = Fn key
- Suppresses event to prevent emoji picker
- Requires Accessibility permission

### AudioRecorder.swift
- AVAudioEngine with 4096-sample buffer tap
- Real-time RMS calculation: `sqrt(sum(x²)/n)`
- Smooth envelope: 40% attack, 15% release
- ±4% random jitter for organic feel
- Publishes `@Published var rmsLevel: Float`

### SpeechRecognizer.swift
- Apple Speech framework with streaming
- `SFSpeechAudioBufferRecognitionRequest`
- Supports multiple languages (default: zh-CN)
- Returns final transcription on Fn release

### WaveformView.swift
- 5 bars with weights: [0.5, 0.8, 1.0, 0.75, 0.55]
- CVDisplayLink-driven 60fps animation
- Height = RMS × weight × jitter × maxHeight
- CAShapeLayer for smooth rendering

### OverlayWindow.swift
- NSPanel with `.nonactivatingPanel` style
- NSVisualEffectView with `.hudWindow` material
- Floating at screen bottom center
- Elastic width: 160-560px based on text length
- Animations: 0.35s entry, 0.25s text transition, 0.22s exit

### TextInjector.swift
- Clipboard + Cmd+V injection
- Detects CJK input method via TIS
- Switches to ABC (US keyboard) if needed
- Restores input method and clipboard after injection

### LLMRefiner.swift
- OpenAI-compatible API integration
- Conservative error correction (homophones, technical terms)
- Async URLSession with 15s timeout
- Preserves correct text unchanged

### SettingsWindowController.swift
- UI for LLM configuration
- Fields: API Base URL, API Key, Model
- Test Connection button
- Settings stored in UserDefaults

### AppDelegate.swift
- Menu bar icon (microphone)
- Language selection submenu
- LLM Refinement toggle + Settings
- Coordinates all modules
- Event binding via Combine

## Build Requirements
- Swift 5.7+
- macOS 13+
- Complete Xcode Command Line Tools (PackageDescription module required)

## Known Issues
- SwiftPM fails on incomplete toolchains (missing PackageDescription)
- Fn key suppression may vary by keyboard layout
- CJK input method detection relies on TIS language tags
- Some apps block clipboard access

## Development Workflow
1. Edit Swift files in `Sources/VoiceInput/`
2. Run `make build` to compile
3. Run `make install` to install to `~/Applications`
4. Test with actual Fn key input
5. Commit with meaningful messages

## Configuration
- Default language: Simplified Chinese (zh-CN)
- LLM disabled by default
- Settings stored in UserDefaults
- API key stored in plain text (use Keychain for production)

## Testing Checklist
- [ ] Fn key monitoring works
- [ ] Audio recording captures sound
- [ ] Waveform animates with voice
- [ ] Speech recognition transcribes correctly
- [ ] Text injects into active app
- [ ] Language switching works
- [ ] LLM refinement (if enabled) corrects errors
- [ ] CJK input method switching works
- [ ] Menu bar icon responds to clicks
