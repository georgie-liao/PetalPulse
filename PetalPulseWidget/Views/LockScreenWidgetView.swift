import WidgetKit
import SwiftUI

struct LockScreenWidgetView: View {
    let entry: AffirmationProvider.Entry
    
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        switch family {
        case .accessoryCircular:
            circularView
        case .accessoryRectangular:
            rectangularView
        case .accessoryInline:
            inlineView
        default:
            inlineView
        }
    }
    
    private var circularView: some View {
        ZStack {
            Circle()
                .fill(.ultraThinMaterial)
            
            VStack(spacing: 2) {
                Image(systemName: entry.affirmation.theme.icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
                
                Text(String(entry.affirmation.theme.rawValue.prefix(4)))
                    .font(.system(.caption2, design: .rounded))
                    .fontWeight(.medium)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
            }
        }
        .widgetURL(DeepLinkHandler.createWidgetURL())
    }
    
    private var rectangularView: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.primary)
                
                if let userName = getUserName(), !userName.isEmpty {
                    Text("Hey \(userName)!")
                        .font(.system(.caption2, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                } else {
                    Text("Daily Petal")
                        .font(.system(.caption2, design: .rounded))
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: entry.affirmation.theme.icon)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.secondary)
            }
            
            Text(personalizedLockScreenText)
                .font(.system(.caption, design: .rounded))
                .fontWeight(.medium)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .foregroundColor(.primary)
        }
        .widgetURL(DeepLinkHandler.createWidgetURL())
    }
    
    private var inlineView: some View {
        HStack(spacing: 4) {
            Image(systemName: "leaf.fill")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.primary)
            
            Text(personalizedInlineText)
                .font(.system(.caption, design: .rounded))
                .fontWeight(.medium)
                .lineLimit(1)
                .foregroundColor(.primary)
        }
        .widgetURL(DeepLinkHandler.createWidgetURL())
    }
    
    private var lockScreenText: String {
        let words = entry.affirmation.text.components(separatedBy: .whitespacesAndNewlines)
        var result = ""
        
        for word in words {
            let testText = result.isEmpty ? word : "\(result) \(word)"
            if testText.count > 60 {
                break
            }
            result = testText
        }
        
        return result.isEmpty ? String(entry.affirmation.text.prefix(60)) : result
    }
    
    private var inlineText: String {
        let words = entry.affirmation.text.components(separatedBy: .whitespacesAndNewlines)
        var result = ""
        
        for word in words {
            let testText = result.isEmpty ? word : "\(result) \(word)"
            if testText.count > 30 {
                break
            }
            result = testText
        }
        
        return result.isEmpty ? String(entry.affirmation.text.prefix(30)) : result
    }
    
    // MARK: - Personalized Text Functions
    
    private var personalizedLockScreenText: String {
        if let userName = getUserName(), !userName.isEmpty {
            return createPersonalizedOneLiner(userName: userName, characterLimit: 60)
        }
        return lockScreenText
    }
    
    private var personalizedInlineText: String {
        if let userName = getUserName(), !userName.isEmpty {
            return createPersonalizedOneLiner(userName: userName, characterLimit: 30)
        }
        return inlineText
    }
    
    private func createPersonalizedOneLiner(userName: String, characterLimit: Int) -> String {
        let originalText = entry.affirmation.text
        let firstName = userName.components(separatedBy: " ").first ?? userName
        
        // Create personalized versions based on theme
        let personalizedOptions = [
            "\(firstName), \(extractKeyMessage(from: originalText))",
            "Hey \(firstName), \(extractKeyMessage(from: originalText))",
            "\(firstName)'s moment: \(extractKeyMessage(from: originalText))"
        ]
        
        // Find the best fit within character limit
        for option in personalizedOptions {
            if option.count <= characterLimit {
                return option
            }
        }
        
        // Fallback: truncate the best option
        let bestOption = personalizedOptions.first ?? originalText
        return String(bestOption.prefix(characterLimit - 3)) + "..."
    }
    
    private func extractKeyMessage(from text: String) -> String {
        // Extract the most meaningful part of the affirmation
        let sentences = text.components(separatedBy: CharacterSet(charactersIn: ".!"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        
        // Get the shortest meaningful sentence
        let shortestSentence = sentences.min { $0.count < $1.count } ?? text
        
        // If still too long, extract key words
        if shortestSentence.count > 40 {
            let words = shortestSentence.components(separatedBy: .whitespacesAndNewlines)
            let keyWords = words.filter { word in
                // Keep important words, filter out common words
                !["the", "a", "an", "and", "or", "but", "in", "on", "at", "to", "for", "of", "with", "by"].contains(word.lowercased())
            }
            
            var result = ""
            for word in keyWords {
                let testPhrase = result.isEmpty ? word : "\(result) \(word)"
                if testPhrase.count > 35 {
                    break
                }
                result = testPhrase
            }
            return result.isEmpty ? shortestSentence : result
        }
        
        return shortestSentence
    }
    
    private func getUserName() -> String? {
        let userDefaults = UserDefaults(suiteName: "group.com.georgeliao.petalpulse")
        return userDefaults?.string(forKey: "userName")
    }
}

#Preview(as: .accessoryCircular) {
    PetalPulseLockScreenWidget()
} timeline: {
    AffirmationEntry(
        date: .now,
        affirmation: Affirmation(
            text: "You are exactly where you need to be.",
            theme: .gratitude
        )
    )
}

#Preview(as: .accessoryRectangular) {
    PetalPulseLockScreenWidget()
} timeline: {
    AffirmationEntry(
        date: .now,
        affirmation: Affirmation(
            text: "Your resilience shines brighter than any challenge you face.",
            theme: .strength
        )
    )
}

#Preview(as: .accessoryInline) {
    PetalPulseLockScreenWidget()
} timeline: {
    AffirmationEntry(
        date: .now,
        affirmation: Affirmation(
            text: "Today brings endless possibilities.",
            theme: .hope
        )
    )
}