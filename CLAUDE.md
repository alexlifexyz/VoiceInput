# Claude Code Context for VoiceInput

## Project Overview
macOS menu bar voice input application. Press Fn to record, release to transcribe and inject text into active input field.

## Key Architecture
- **Fn Key Monitoring**: CGEvent tap (FnKeyMonitor.swift)
- **Audio Recording**: AVAudioEngine with RMS calculation (AudioRecorder.swift)
- **Speech Recognition**: Apple Speech framework with streaming (SpeechRecognizer.swift)
- **Text Injection**: Clipboard + Cmd+V with CJK input method switching (TextInjector.swift)
- **UI**: NSPanel floating window with waveform animation (OverlayWindow.swift, WaveformView.swift)
- **LLM Integration**: OpenAI-compatible API for error correction (LLMRefiner.swift)
- **Menu Bar**: NSStatusItem with language/LLM settings (AppDelegate.swift)

## Build & Run
```bash
make build          # Swift build -c release
make install        # Install to ~/Applications with ad-hoc signing
make run            # Build and run
make clean          # Clean artifacts
```

## Cross-Machine Setup

### For Gemini (Google AI Studio)
1. Copy entire project to new machine
2. Create `.gemini-context.md` with:
   - Project structure overview
   - Key module responsibilities
   - Build requirements (Swift 5.7+, macOS 13+)
   - Known issues (SwiftPM module resolution on incomplete toolchains)

### For Claude Code (Anthropic)
1. Use this CLAUDE.md file as primary context
2. Memory system at `/Users/hezhanwei/.claude/projects/-Users-hezhanwei-studio/memory/`
3. Key memories to load:
   - Project goals and architecture
   - Build environment constraints
   - Cross-tool collaboration patterns

### For CoX (Code Exchange)
1. Push to GitHub with full documentation
2. Include ARCHITECTURE.md for system design
3. Include SETUP.md for environment configuration
4. Tag releases with version numbers

## Important Notes
- Swift toolchain must be complete (PackageDescription module required)
- Requires macOS 13+ for NSPanel and Speech framework
- Accessibility permission needed for Fn key monitoring
- Microphone permission needed for audio recording
- Ad-hoc code signing used for local development

## Development Workflow
1. Edit Swift files in Sources/VoiceInput/
2. Run `make build` to compile
3. Run `make install` to install to ~/Applications
4. Test with actual Fn key input
5. Commit with meaningful messages

## Known Limitations
- SwiftPM build fails on incomplete Command Line Tools (missing PackageDescription)
- Waveform animation requires CVDisplayLink (60fps)
- Text injection may fail on apps with clipboard restrictions
- LLM refinement requires valid OpenAI API credentials
