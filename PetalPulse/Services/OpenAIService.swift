import Foundation
import Security
import Combine

class OpenAIService: ObservableObject {
    static let shared = OpenAIService()
    
    private let baseURL = "https://api.openai.com/v1/chat/completions"
    
    @Published var isGenerating = false
    @Published var lastError: String?
    
    private init() {}
    
    private var apiKey: String? {
        get {
            return getKeychainValue(for: "openai_api_key")
        }
        set {
            if let newValue = newValue {
                setKeychainValue(newValue, for: "openai_api_key")
            } else {
                deleteKeychainValue(for: "openai_api_key")
            }
        }
    }
    
    var hasApiKey: Bool {
        return apiKey != nil && !apiKey!.isEmpty
    }
    
    func setApiKey(_ key: String) {
        apiKey = key.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    func generateAffirmations(
        count: Int = 30,
        theme: AffirmationTheme,
        toneSettings: ToneSettings = ToneSettings(),
        userName: String? = nil,
        mood: Int? = nil,
        timeOfDay: TimeOfDay = .current,
        isPoetic: Bool = false
    ) async throws -> [Affirmation] {
        
        guard let apiKey = apiKey else {
            throw OpenAIError.noApiKey
        }
        
        await MainActor.run {
            isGenerating = true
            lastError = nil
        }
        
        let prompt = buildPrompt(
            count: count,
            theme: theme,
            toneSettings: toneSettings,
            userName: userName,
            mood: mood,
            timeOfDay: timeOfDay,
            isPoetic: isPoetic
        )
        
        let model = isPoetic ? "gpt-4o" : "gpt-4o-mini"
        
        let requestBody = OpenAIRequest(
            model: model,
            messages: [
                OpenAIMessage(role: "system", content: systemPrompt),
                OpenAIMessage(role: "user", content: prompt)
            ],
            temperature: 0.8,
            maxTokens: isPoetic ? 2000 : 1500
        )
        
        guard let url = URL(string: baseURL) else {
            throw OpenAIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONEncoder().encode(requestBody)
        } catch {
            await MainActor.run { isGenerating = false }
            throw OpenAIError.encodingError
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                await MainActor.run { isGenerating = false }
                throw OpenAIError.invalidResponse
            }
            
            guard httpResponse.statusCode == 200 else {
                await MainActor.run { isGenerating = false }
                throw OpenAIError.httpError(httpResponse.statusCode)
            }
            
            let openAIResponse = try JSONDecoder().decode(OpenAIResponse.self, from: data)
            
            guard let content = openAIResponse.choices.first?.message.content else {
                await MainActor.run { isGenerating = false }
                throw OpenAIError.noContent
            }
            
            let affirmations = parseAffirmations(
                from: content,
                theme: theme,
                mood: mood,
                timeOfDay: timeOfDay,
                isPoetic: isPoetic
            )
            
            await MainActor.run { isGenerating = false }
            return affirmations
            
        } catch {
            await MainActor.run {
                isGenerating = false
                lastError = error.localizedDescription
            }
            throw error
        }
    }
    
    private func buildPrompt(
        count: Int,
        theme: AffirmationTheme,
        toneSettings: ToneSettings,
        userName: String?,
        mood: Int?,
        timeOfDay: TimeOfDay,
        isPoetic: Bool
    ) -> String {
        var prompt = """
        Generate \(count) personalized daily affirmations with the following parameters:
        
        Theme: \(theme.rawValue) - \(theme.description)
        Time of Day: \(timeOfDay.rawValue) (\(timeOfDay.promptAdjective))
        """
        
        if let userName = userName, !userName.isEmpty {
            prompt += "\nPersonalize for: \(userName)"
        }
        
        if let mood = mood {
            let moodDescription = MoodEntry(mood: mood, date: Date()).description
            prompt += "\nCurrent mood: \(moodDescription) (\(mood)/2)"
        }
        
        prompt += "\nTone preferences:"
        prompt += "\n- Energy level: \(toneSettings.energyDescription)"
        prompt += "\n- Communication style: \(toneSettings.boldnessDescription)"
        
        if isPoetic {
            prompt += """
            
            🌸 POETIC MODE (25-40 words each):
            - Craft lyrical, flowing affirmations with rich metaphors
            - Use nature imagery: blooming flowers, flowing rivers, soaring eagles
            - Include sensory details: warmth, light, texture, sound
            - Create gentle rhythm and emotional resonance
            - Paint beautiful mental images that inspire
            """
        } else {
            prompt += """
            
            💎 CLARITY MODE (15-25 words each):
            - Create crystal-clear, memorable affirmations
            - Use powerful, confident language
            - Focus on actionable insights and inner strength
            - Make each word count - no filler
            - Ensure instant emotional impact
            """
        }
        
        prompt += """
        
        🎨 Theme Keywords: \(theme.promptKeywords.joined(separator: ", "))
        
        ⚡ Energy Context:
        - Current time demands \(timeOfDay.promptAdjective) energy
        - User prefers \(toneSettings.energyDescription.lowercased()) energy level
        - Communication style should be \(toneSettings.boldnessDescription.lowercased())
        
        📝 OUTPUT FORMAT:
        Return ONLY the affirmations, numbered 1-\(count), one per line.
        
        🎯 QUALITY CHECKLIST for each affirmation:
        ✓ Personally meaningful and authentic
        ✓ Perfectly matches \(timeOfDay.rawValue.lowercased()) energy
        ✓ Embodies \(theme.rawValue) essence
        ✓ Uses preferred tone (\(toneSettings.energyDescription) + \(toneSettings.boldnessDescription))
        ✓ Creates emotional connection and inspiration
        """
        
        return prompt
    }
    
    private let systemPrompt = """
    You are PetalPulse's AI affirmation specialist, creating deeply personal and beautiful daily affirmations. 

    Your affirmations should be:
    - Authentically personal and meaningful
    - Written with exquisite emotional intelligence  
    - Beautifully crafted using poetic language (when requested)
    - Specifically attuned to the person's current mood and time of day
    - Free from generic phrases and clichés
    - Culturally sensitive and universally inspiring
    - Actionable and empowering

    Writing Style Guidelines:
    - Use vivid, sensory language that creates emotional connection
    - Incorporate nature metaphors that align with PetalPulse's botanical theme
    - Speak directly to the person's soul, not just their mind
    - Create affirmations that feel like a wise, loving friend speaking
    - Balance strength with gentleness based on tone preferences
    
    Remember: Each affirmation is a "petal" of wisdom meant to bloom throughout the person's day.
    """
    
    private func parseAffirmations(
        from content: String,
        theme: AffirmationTheme,
        mood: Int?,
        timeOfDay: TimeOfDay,
        isPoetic: Bool
    ) -> [Affirmation] {
        let lines = content.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        
        var affirmations: [Affirmation] = []
        
        for line in lines {
            let cleanedLine = line
                .replacingOccurrences(of: #"^\d+\.\s*"#, with: "", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            
            if !cleanedLine.isEmpty && cleanedLine.count > 10 {
                let affirmation = Affirmation(
                    text: cleanedLine,
                    theme: theme,
                    mood: mood,
                    timeOfDay: timeOfDay,
                    isFromCache: false,
                    isPoetic: isPoetic
                )
                affirmations.append(affirmation)
            }
        }
        
        return affirmations
    }
}

enum OpenAIError: LocalizedError {
    case noApiKey
    case invalidURL
    case encodingError
    case invalidResponse
    case httpError(Int)
    case noContent
    
    var errorDescription: String? {
        switch self {
        case .noApiKey:
            return "No API key configured"
        case .invalidURL:
            return "Invalid API URL"
        case .encodingError:
            return "Failed to encode request"
        case .invalidResponse:
            return "Invalid response from server"
        case .httpError(let code):
            return "HTTP error: \(code)"
        case .noContent:
            return "No content in response"
        }
    }
}

struct OpenAIRequest: Codable {
    let model: String
    let messages: [OpenAIMessage]
    let temperature: Double
    let maxTokens: Int
    
    enum CodingKeys: String, CodingKey {
        case model, messages, temperature
        case maxTokens = "max_tokens"
    }
}

struct OpenAIMessage: Codable {
    let role: String
    let content: String
}

struct OpenAIResponse: Codable {
    let choices: [OpenAIChoice]
}

struct OpenAIChoice: Codable {
    let message: OpenAIMessage
}

extension OpenAIService {
    private func setKeychainValue(_ value: String, for key: String) {
        let data = value.data(using: .utf8)!
        let query = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ] as [String: Any]
        
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }
    
    private func getKeychainValue(for key: String) -> String? {
        let query = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: kCFBooleanTrue!,
            kSecMatchLimit as String: kSecMatchLimitOne
        ] as [String: Any]
        
        var dataTypeRef: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &dataTypeRef)
        
        if status == noErr {
            if let data = dataTypeRef as? Data {
                return String(data: data, encoding: .utf8)
            }
        }
        return nil
    }
    
    private func deleteKeychainValue(for key: String) {
        let query = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ] as [String: Any]
        
        SecItemDelete(query as CFDictionary)
    }
}