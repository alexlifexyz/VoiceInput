import Foundation

enum UserDefaultsKeys {
    static let selectedLanguage = "VoiceInput.selectedLanguage"
    static let llmEnabled = "VoiceInput.llmEnabled"
    static let llmBaseURL = "VoiceInput.llmBaseURL"
    static let llmAPIKey = "VoiceInput.llmAPIKey"
    static let llmModel = "VoiceInput.llmModel"

    static let defaultLanguage = "zh-CN"
    static let defaultLLMModel = "gpt-4o-mini"
}

enum SupportedLanguage: String, CaseIterable {
    case english = "en-US"
    case simplifiedChinese = "zh-CN"
    case traditionalChinese = "zh-TW"
    case japanese = "ja-JP"
    case korean = "ko-KR"

    var displayName: String {
        switch self {
        case .english: return "English"
        case .simplifiedChinese: return "简体中文"
        case .traditionalChinese: return "繁體中文"
        case .japanese: return "日本語"
        case .korean: return "한국어"
        }
    }
}
