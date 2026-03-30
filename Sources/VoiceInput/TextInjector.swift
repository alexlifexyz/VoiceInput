import AppKit
import Carbon

class TextInjector {
    private let pasteboard = NSPasteboard.general

    func inject(text: String) {
        let originalContent = pasteboard.string(forType: .string) ?? ""

        // Save current input source
        guard let currentSource = TISCopyCurrentInputSource() else {
            pasteText(text)
            return
        }

        let isCJK = isCJKInputMethod(currentSource)

        if isCJK {
            // Switch to ABC input source
            if let abcSource = findABCInputSource() {
                TISSelectInputSource(abcSource)
                usleep(100000) // 100ms delay
            }
        }

        // Paste text
        pasteText(text)

        // Restore input source
        if isCJK {
            TISSelectInputSource(currentSource)
        }

        // Restore clipboard
        usleep(100000)
        pasteboard.clearContents()
        pasteboard.setString(originalContent, forType: .string)
    }

    private func pasteText(_ text: String) {
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)

        // Simulate Cmd+V
        let source = CGEventSource(stateID: .hidSystemState)
        let vKeyCode: CGKeyCode = 9 // V key

        let keyDown = CGEvent(keyboardEventSource: source, virtualKey: vKeyCode, keyDown: true)
        let keyUp = CGEvent(keyboardEventSource: source, virtualKey: vKeyCode, keyDown: false)

        keyDown?.flags = .maskCommand
        keyUp?.flags = .maskCommand

        keyDown?.post(tap: .cghidEventTap)
        usleep(50000)
        keyUp?.post(tap: .cghidEventTap)
    }

    private func isCJKInputMethod(_ source: TISInputSource) -> Bool {
        guard let langs = TISGetInputSourceProperty(source, kTISPropertyInputSourceLanguages) as? [String] else {
            return false
        }

        for lang in langs {
            if lang.hasPrefix("zh") || lang.hasPrefix("ja") || lang.hasPrefix("ko") {
                return true
            }
        }
        return false
    }

    private func findABCInputSource() -> TISInputSource? {
        guard let sources = TISCreateInputSourceList(nil, false) as? [TISInputSource] else {
            return nil
        }

        for source in sources {
            if let id = TISGetInputSourceProperty(source, kTISPropertyInputSourceID) as? String {
                if id == "com.apple.keylayout.US" {
                    return source
                }
            }
        }
        return nil
    }
}
