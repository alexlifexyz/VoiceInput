import AppKit

class SettingsWindowController: NSWindowController {
    private let baseURLField = NSTextField()
    private let apiKeyField = NSSecureTextField()
    private let modelField = NSTextField()
    private let testButton = NSButton()
    private let saveButton = NSButton()
    private let statusLabel = NSTextField()
    private let llmRefiner = LLMRefiner()

    init() {
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 500, height: 320),
                              styleMask: [.titled, .closable, .miniaturizable, .resizable],
                              backing: .buffered,
                              defer: false)
        window.title = "LLM Settings"
        window.center()

        super.init(window: window)

        setupUI()
        loadSettings()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        guard let contentView = window?.contentView else { return }

        let scrollView = NSScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(scrollView)

        let stackView = NSStackView()
        stackView.orientation = .vertical
        stackView.spacing = 12
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.edgeInsets = NSEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)

        // Base URL
        let baseURLLabel = NSTextField(labelWithString: "API Base URL:")
        baseURLField.placeholderString = "https://api.openai.com/v1"
        baseURLField.translatesAutoresizingMaskIntoConstraints = false

        let baseURLContainer = NSStackView(views: [baseURLLabel, baseURLField])
        baseURLContainer.orientation = .vertical
        baseURLContainer.spacing = 4

        // API Key
        let apiKeyLabel = NSTextField(labelWithString: "API Key:")
        apiKeyField.placeholderString = "sk-..."
        apiKeyField.translatesAutoresizingMaskIntoConstraints = false

        let apiKeyContainer = NSStackView(views: [apiKeyLabel, apiKeyField])
        apiKeyContainer.orientation = .vertical
        apiKeyContainer.spacing = 4

        // Model
        let modelLabel = NSTextField(labelWithString: "Model:")
        modelField.placeholderString = "gpt-4o-mini"
        modelField.translatesAutoresizingMaskIntoConstraints = false

        let modelContainer = NSStackView(views: [modelLabel, modelField])
        modelContainer.orientation = .vertical
        modelContainer.spacing = 4

        // Buttons
        testButton.title = "Test Connection"
        testButton.target = self
        testButton.action = #selector(testConnection)

        saveButton.title = "Save"
        saveButton.target = self
        saveButton.action = #selector(saveSettings)

        let buttonContainer = NSStackView(views: [testButton, saveButton])
        buttonContainer.spacing = 8

        // Status label
        statusLabel.stringValue = ""
        statusLabel.textColor = .gray
        statusLabel.font = NSFont.systemFont(ofSize: 12)

        stackView.addArrangedSubview(baseURLContainer)
        stackView.addArrangedSubview(apiKeyContainer)
        stackView.addArrangedSubview(modelContainer)
        stackView.addArrangedSubview(buttonContainer)
        stackView.addArrangedSubview(statusLabel)

        scrollView.documentView = stackView

        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: contentView.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }

    private func loadSettings() {
        baseURLField.stringValue = UserDefaults.standard.string(forKey: UserDefaultsKeys.llmBaseURL) ?? "https://api.openai.com/v1"
        apiKeyField.stringValue = UserDefaults.standard.string(forKey: UserDefaultsKeys.llmAPIKey) ?? ""
        modelField.stringValue = UserDefaults.standard.string(forKey: UserDefaultsKeys.llmModel) ?? UserDefaultsKeys.defaultLLMModel
    }

    @objc private func testConnection() {
        let baseURL = baseURLField.stringValue
        let apiKey = apiKeyField.stringValue
        let model = modelField.stringValue

        guard !baseURL.isEmpty, !apiKey.isEmpty, !model.isEmpty else {
            statusLabel.stringValue = "Please fill in all fields"
            statusLabel.textColor = .red
            return
        }

        statusLabel.stringValue = "Testing..."
        statusLabel.textColor = .gray

        llmRefiner.testConnection(baseURL: baseURL, apiKey: apiKey, model: model) { [weak self] success, message in
            DispatchQueue.main.async {
                self?.statusLabel.stringValue = message
                self?.statusLabel.textColor = success ? .green : .red
            }
        }
    }

    @objc private func saveSettings() {
        UserDefaults.standard.set(baseURLField.stringValue, forKey: UserDefaultsKeys.llmBaseURL)
        UserDefaults.standard.set(apiKeyField.stringValue, forKey: UserDefaultsKeys.llmAPIKey)
        UserDefaults.standard.set(modelField.stringValue, forKey: UserDefaultsKeys.llmModel)

        statusLabel.stringValue = "Settings saved"
        statusLabel.textColor = .green

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.statusLabel.stringValue = ""
        }
    }
}
