# Setup Guide for VoiceInput

## Prerequisites

- macOS 13 or later
- Swift 5.7 or later
- Xcode Command Line Tools (complete installation)
- Git

## Installation

### 1. Clone Repository
```bash
git clone https://github.com/yourusername/VoiceInput.git
cd VoiceInput
```

### 2. Build
```bash
make build
```

If you encounter `PackageDescription` module errors:
- Ensure complete Xcode Command Line Tools: `xcode-select --install`
- Or install full Xcode from App Store

### 3. Install
```bash
make install
```

This installs to `~/Applications/VoiceInput.app` with ad-hoc code signing.

### 4. Grant Permissions

Launch the app and grant permissions when prompted:
1. **Microphone**: System Settings → Privacy & Security → Microphone → Add VoiceInput
2. **Accessibility**: System Settings → Privacy & Security → Accessibility → Add VoiceInput

## Configuration

### Language Selection
1. Click menu bar icon (microphone)
2. Select Language → Choose desired language
3. Default: Simplified Chinese (zh-CN)

### LLM Refinement (Optional)

#### Enable
1. Click menu bar icon
2. LLM Refinement → Enable LLM Refinement

#### Configure
1. Click menu bar icon
2. LLM Refinement → Settings
3. Fill in:
   - **API Base URL**: `https://api.openai.com/v1` (or compatible endpoint)
   - **API Key**: Your OpenAI API key (or compatible)
   - **Model**: `gpt-4o-mini` (or other model)
4. Click "Test Connection" to verify
5. Click "Save"

## Development

### Build Targets
```bash
make build          # Compile release binary
make run            # Build and run
make install        # Install to ~/Applications
make clean          # Remove build artifacts
```

### Project Structure
```
Sources/VoiceInput/
├── main.swift                    # Entry point
├── AppDelegate.swift             # Menu bar + coordination
├── FnKeyMonitor.swift            # Fn key detection
├── AudioRecorder.swift           # Audio capture + RMS
├── SpeechRecognizer.swift        # Speech recognition
├── TextInjector.swift            # Text injection
├── LLMRefiner.swift              # LLM error correction
├── OverlayWindow.swift           # Floating window
├── WaveformView.swift            # Waveform animation
├── SettingsWindowController.swift # Settings UI
├── UserDefaultsKeys.swift        # Constants
└── Resources/
    └── Info.plist
```

### Debugging

#### Enable Logging
Add to `AppDelegate.swift`:
```swift
import os.log
let logger = Logger(subsystem: "com.user.VoiceInput", category: "main")
logger.info("Event: \(event)")
```

#### Check Permissions
```bash
# Microphone
launchctl list | grep -i audio

# Accessibility
sqlite3 ~/Library/Application\ Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.ApplicationRecentDocuments/com.apple.LSSharedFileList.RecentApplications.sfl2 "SELECT * FROM item WHERE item LIKE '%VoiceInput%';"
```

#### View Logs
```bash
log stream --predicate 'process == "VoiceInput"'
```

#### Reset Settings
```bash
defaults delete com.user.VoiceInput
```

## Troubleshooting

### Build Fails with "PackageDescription" Error
**Cause**: Incomplete Swift toolchain
**Solution**:
```bash
xcode-select --install
# Or install full Xcode from App Store
```

### Fn Key Not Working
**Cause**: Missing Accessibility permission
**Solution**: Grant Accessibility permission in System Settings

### No Audio Input
**Cause**: Missing Microphone permission
**Solution**: Grant Microphone permission in System Settings

### Text Not Injecting
**Cause**: Target app doesn't have focus or blocks clipboard
**Solution**:
- Ensure target app has focus
- Try a different app (e.g., Notes, TextEdit)
- Some apps (browsers, terminals) may have restrictions

### LLM Not Working
**Cause**: Invalid API credentials or network issue
**Solution**:
1. Verify API key is correct
2. Check network connectivity
3. Use "Test Connection" in Settings
4. Check API service status

## Cross-Machine Setup

### For Gemini (Google AI Studio)
1. Create `.gemini-context.md` with project overview
2. Include key module descriptions
3. Note build requirements

### For Claude Code (Anthropic)
1. Use `CLAUDE.md` as primary context
2. Check `/Users/hezhanwei/.claude/projects/-Users-hezhanwei-studio/memory/` for project memory
3. Load relevant memories before starting work

### For CoX (Code Exchange)
1. Push to GitHub with full documentation
2. Tag releases: `git tag -a v1.0.0 -m "Initial release"`
3. Create GitHub releases with build instructions

## Performance Tips

- **Waveform Animation**: Smooth at 60fps on M1/M2 Macs
- **Speech Recognition**: ~1-2 seconds for typical sentences
- **LLM Refinement**: ~2-5 seconds depending on API latency
- **Text Injection**: ~200ms total

## Security Notes

- API keys stored in UserDefaults (not encrypted)
- For production: use Keychain for API key storage
- Clipboard content is temporary (restored after injection)
- No data sent to external services except LLM API (if enabled)

## Support

- Check `README.md` for feature overview
- Check `ARCHITECTURE.md` for technical details
- Check `CLAUDE.md` for Claude Code context
- Report issues on GitHub
