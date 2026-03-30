import Foundation

class LLMRefiner {
    private let session = URLSession.shared

    func refine(text: String, completion: @escaping (String) -> Void) {
        let isEnabled = UserDefaults.standard.bool(forKey: UserDefaultsKeys.llmEnabled)
        guard isEnabled else {
            completion(text)
            return
        }

        let baseURL = UserDefaults.standard.string(forKey: UserDefaultsKeys.llmBaseURL) ?? "https://api.openai.com/v1"
        let apiKey = UserDefaults.standard.string(forKey: UserDefaultsKeys.llmAPIKey) ?? ""
        let model = UserDefaults.standard.string(forKey: UserDefaultsKeys.llmModel) ?? UserDefaultsKeys.defaultLLMModel

        guard !apiKey.isEmpty else {
            completion(text)
            return
        }

        let systemPrompt = """
        You are a conservative speech recognition error corrector. Your job is to fix ONLY obvious speech recognition errors:
        1. Chinese homophones (e.g., "配森" → "Python", "杰森" → "JSON")
        2. English technical terms misheard as Chinese
        3. Clear typos from speech recognition

        IMPORTANT: Do NOT modify, rephrase, or delete any text that looks correct. If the input looks correct, return it EXACTLY as-is.
        Return ONLY the corrected text, no explanation.
        """

        let payload: [String: Any] = [
            "model": model,
            "messages": [
                ["role": "system", "content": systemPrompt],
                ["role": "user", "content": text]
            ],
            "temperature": 0.3,
            "max_tokens": 500
        ]

        guard let jsonData = try? JSONSerialization.data(withJSONObject: payload) else {
            completion(text)
            return
        }

        var request = URLRequest(url: URL(string: "\(baseURL)/chat/completions")!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = jsonData
        request.timeoutInterval = 15

        session.dataTask(with: request) { data, response, error in
            guard let data = data, error == nil else {
                completion(text)
                return
            }

            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let choices = json["choices"] as? [[String: Any]],
               let firstChoice = choices.first,
               let message = firstChoice["message"] as? [String: Any],
               let content = message["content"] as? String {
                completion(content.trimmingCharacters(in: .whitespacesAndNewlines))
            } else {
                completion(text)
            }
        }.resume()
    }

    func testConnection(baseURL: String, apiKey: String, model: String, completion: @escaping (Bool, String) -> Void) {
        let payload: [String: Any] = [
            "model": model,
            "messages": [
                ["role": "user", "content": "test"]
            ],
            "max_tokens": 10
        ]

        guard let jsonData = try? JSONSerialization.data(withJSONObject: payload) else {
            completion(false, "Failed to encode request")
            return
        }

        var request = URLRequest(url: URL(string: "\(baseURL)/chat/completions")!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = jsonData
        request.timeoutInterval = 10

        session.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(false, "Connection failed: \(error.localizedDescription)")
                return
            }

            if let httpResponse = response as? HTTPURLResponse {
                if httpResponse.statusCode == 200 {
                    completion(true, "Connection successful")
                } else {
                    completion(false, "HTTP \(httpResponse.statusCode)")
                }
            } else {
                completion(false, "Invalid response")
            }
        }.resume()
    }
}
