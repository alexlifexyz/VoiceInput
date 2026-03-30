import AppKit
import Combine

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var fnKeyMonitor: FnKeyMonitor?
    var audioRecorder: AudioRecorder?
    var speechRecognizer: SpeechRecognizer?
    var overlayWindow: OverlayWindow?
    var textInjector: TextInjector?
    var llmRefiner: LLMRefiner?
    var settingsWindow: SettingsWindowController?

    private var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusItem()
        setupRecognition()
        setupFnKeyMonitor()
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "mic.fill", accessibilityDescription: "VoiceInput")
            button.image?.size = NSSize(width: 18, height: 18)
        }

        let menu = NSMenu()

        // Language submenu
        let languageMenu = NSMenu()
        for lang in SupportedLanguage.allCases {
            let item = NSMenuItem(title: lang.displayName, action: #selector(selectLanguage(_:)), keyEquivalent: "")
            item.representedObject = lang.rawValue
            let currentLang = UserDefaults.standard.string(forKey: UserDefaultsKeys.selectedLanguage) ?? UserDefaultsKeys.defaultLanguage
            item.state = (lang.rawValue == currentLang) ? .on : .off
            languageMenu.addItem(item)
        }
        let languageItem = NSMenuItem(title: "Language", action: nil, keyEquivalent: "")
        languageItem.submenu = languageMenu
        menu.addItem(languageItem)

        menu.addItem(NSMenuItem.separator())

        // LLM Refinement submenu
        let llmMenu = NSMenu()
        let llmToggle = NSMenuItem(title: "Enable LLM Refinement", action: #selector(toggleLLM(_:)), keyEquivalent: "")
        let isLLMEnabled = UserDefaults.standard.bool(forKey: UserDefaultsKeys.llmEnabled)
        llmToggle.state = isLLMEnabled ? .on : .off
        llmMenu.addItem(llmToggle)
        llmMenu.addItem(NSMenuItem.separator())
        llmMenu.addItem(NSMenuItem(title: "Settings...", action: #selector(openLLMSettings(_:)), keyEquivalent: ""))
        let llmItem = NSMenuItem(title: "LLM Refinement", action: nil, keyEquivalent: "")
        llmItem.submenu = llmMenu
        menu.addItem(llmItem)

        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))

        statusItem?.menu = menu
    }

    private func setupRecognition() {
        audioRecorder = AudioRecorder()
        speechRecognizer = SpeechRecognizer()
        textInjector = TextInjector()
        llmRefiner = LLMRefiner()
        overlayWindow = OverlayWindow()
    }

    private func setupFnKeyMonitor() {
        fnKeyMonitor = FnKeyMonitor()
        fnKeyMonitor?.onFnKeyDown = { [weak self] in
            self?.handleFnKeyDown()
        }
        fnKeyMonitor?.onFnKeyUp = { [weak self] in
            self?.handleFnKeyUp()
        }
    }

    private func handleFnKeyDown() {
        cancellables.removeAll()
        audioRecorder?.startRecording()
        overlayWindow?.show()

        audioRecorder?.$rmsLevel
            .receive(on: DispatchQueue.main)
            .sink { [weak self] rms in
                self?.overlayWindow?.updateWaveform(rms: rms)
            }
            .store(in: &cancellables)
    }

    private func handleFnKeyUp() {
        audioRecorder?.stopRecording()
        cancellables.removeAll()

        let currentLang = UserDefaults.standard.string(forKey: UserDefaultsKeys.selectedLanguage) ?? UserDefaultsKeys.defaultLanguage
        speechRecognizer?.setLanguage(currentLang)

        speechRecognizer?.recognize { [weak self] text in
            guard let self = self else { return }

            if text.isEmpty {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.overlayWindow?.hide()
                }
                return
            }

            self.overlayWindow?.updateText(text)

            let isLLMEnabled = UserDefaults.standard.bool(forKey: UserDefaultsKeys.llmEnabled)
            if isLLMEnabled {
                self.overlayWindow?.setStatus("Refining...")
                self.llmRefiner?.refine(text: text) { refinedText in
                    self.textInjector?.inject(text: refinedText)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        self.overlayWindow?.hide()
                    }
                }
            } else {
                self.textInjector?.inject(text: text)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.overlayWindow?.hide()
                }
            }
        }
    }

    @objc private func selectLanguage(_ sender: NSMenuItem) {
        if let lang = sender.representedObject as? String {
            UserDefaults.standard.set(lang, forKey: UserDefaultsKeys.selectedLanguage)
            speechRecognizer?.setLanguage(lang)
            updateLanguageMenuState()
        }
    }

    @objc private func toggleLLM(_ sender: NSMenuItem) {
        let isEnabled = UserDefaults.standard.bool(forKey: UserDefaultsKeys.llmEnabled)
        UserDefaults.standard.set(!isEnabled, forKey: UserDefaultsKeys.llmEnabled)
        sender.state = !isEnabled ? .on : .off
    }

    @objc private func openLLMSettings(_ sender: NSMenuItem) {
        if settingsWindow == nil {
            settingsWindow = SettingsWindowController()
        }
        settingsWindow?.showWindow(nil)
    }

    private func updateLanguageMenuState() {
        guard let menu = statusItem?.menu else { return }
        let currentLang = UserDefaults.standard.string(forKey: UserDefaultsKeys.selectedLanguage) ?? UserDefaultsKeys.defaultLanguage

        if let languageItem = menu.item(withTitle: "Language"),
           let languageMenu = languageItem.submenu {
            for item in languageMenu.items {
                item.state = (item.representedObject as? String == currentLang) ? .on : .off
            }
        }
    }
}
