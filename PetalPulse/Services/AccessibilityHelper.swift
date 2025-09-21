import SwiftUI

struct AccessibilityHelper {
    static func affirmationLabel(for affirmation: Affirmation, withTheme: Bool = true) -> String {
        var label = "Daily affirmation: \(affirmation.text)"
        
        if withTheme {
            label += ". Theme: \(affirmation.theme.rawValue)"
        }
        
        if affirmation.isPoetic {
            label += ". Poetic mode"
        }
        
        return label
    }
    
    static func moodLabel(for mood: Int) -> String {
        let entry = MoodEntry(mood: mood, date: Date())
        return "\(entry.emoji) \(entry.description) mood"
    }
    
    static func themeLabel(for theme: AffirmationTheme) -> String {
        return "\(theme.rawValue): \(theme.description)"
    }
    
    static func buttonLabel(_ text: String, isDisabled: Bool = false) -> String {
        var label = text
        if isDisabled {
            label += ", disabled"
        }
        return label
    }
    
    static func toneSliderLabel(value: Double, type: ToneSliderType) -> String {
        let description = type == .energy ? 
            ToneSettings(energyLevel: value).energyDescription :
            ToneSettings(boldnessLevel: value).boldnessDescription
        
        return "\(type.rawValue) level: \(description)"
    }
    
    static func widgetAccessibilityLabel(for affirmation: Affirmation) -> String {
        return "PetalPulse widget. \(affirmationLabel(for: affirmation)). Double tap to open app."
    }
}

enum ToneSliderType: String {
    case energy = "Energy"
    case boldness = "Communication style"
}

extension View {
    func affirmationAccessibility(_ affirmation: Affirmation) -> some View {
        self.accessibilityLabel(AccessibilityHelper.affirmationLabel(for: affirmation))
            .accessibilityHint("Double tap to share this affirmation")
            .accessibilityAddTraits(.isButton)
    }
    
    func moodAccessibility(_ mood: Int, isSelected: Bool) -> some View {
        self.accessibilityLabel(AccessibilityHelper.moodLabel(for: mood))
            .accessibilityHint(isSelected ? "Currently selected" : "Double tap to select")
            .accessibilityAddTraits(.isButton)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
    
    func themeAccessibility(_ theme: AffirmationTheme, isSelected: Bool) -> some View {
        self.accessibilityLabel(AccessibilityHelper.themeLabel(for: theme))
            .accessibilityHint(isSelected ? "Currently selected" : "Double tap to select")
            .accessibilityAddTraits(.isButton)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
    
    func refreshButtonAccessibility(isGenerating: Bool) -> some View {
        self.accessibilityLabel("Refresh affirmation")
            .accessibilityHint(isGenerating ? "Generating new affirmation" : "Double tap to get a new affirmation")
            .accessibilityAddTraits(.isButton)
    }
    
    func navigationButtonAccessibility(_ direction: String) -> some View {
        self.accessibilityLabel("\(direction) affirmation")
            .accessibilityHint("Double tap to navigate to \(direction.lowercased()) affirmation")
            .accessibilityAddTraits(.isButton)
    }
    
    func toneSliderAccessibility(_ value: Double, type: ToneSliderType) -> some View {
        self.accessibilityLabel(AccessibilityHelper.toneSliderLabel(value: value, type: type))
            .accessibilityHint("Swipe up or down to adjust")
            .accessibilityValue("\(Int((value + 1) * 50)) percent")
    }
}

struct ErrorHandling {
    static func handleOpenAIError(_ error: Error) -> String {
        if let openAIError = error as? OpenAIError {
            switch openAIError {
            case .noApiKey:
                return "Please add your OpenAI API key in Settings to generate personalized affirmations."
            case .invalidURL:
                return "Unable to connect to OpenAI. Please check your internet connection."
            case .httpError(let code):
                switch code {
                case 401:
                    return "Invalid API key. Please check your OpenAI API key in Settings."
                case 429:
                    return "Rate limit exceeded. Please try again in a few minutes."
                case 500...599:
                    return "OpenAI service is temporarily unavailable. Please try again later."
                default:
                    return "Request failed with error code \(code). Please try again."
                }
            case .noContent:
                return "No affirmation was generated. Please try again."
            default:
                return "Failed to generate affirmation. Please try again."
            }
        }
        
        if error.localizedDescription.contains("network") || error.localizedDescription.contains("internet") {
            return "No internet connection. Please check your network and try again."
        }
        
        return "Something went wrong. Please try again."
    }
    
    static func showErrorAlert(message: String) {
        DispatchQueue.main.async {
            guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let window = windowScene.windows.first else { return }
            
            let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            
            window.rootViewController?.present(alert, animated: true)
        }
    }
}