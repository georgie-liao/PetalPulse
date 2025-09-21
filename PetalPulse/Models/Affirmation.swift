import Foundation

struct Affirmation: Identifiable, Codable {
    let id: UUID
    let text: String
    let theme: AffirmationTheme
    let mood: Int?
    let timeOfDay: TimeOfDay
    let createdAt: Date
    let isFromCache: Bool
    let isPoetic: Bool
    
    init(text: String, theme: AffirmationTheme, mood: Int? = nil, timeOfDay: TimeOfDay = .current, isFromCache: Bool = false, isPoetic: Bool = false) {
        self.id = UUID()
        self.text = text
        self.theme = theme
        self.mood = mood
        self.timeOfDay = timeOfDay
        self.createdAt = Date()
        self.isFromCache = isFromCache
        self.isPoetic = isPoetic
    }
    
    var shortForm: String {
        if text.count <= 60 {
            return text
        }
        
        let words = text.components(separatedBy: .whitespacesAndNewlines)
        var shortText = ""
        
        for word in words {
            let testText = shortText.isEmpty ? word : "\(shortText) \(word)"
            if testText.count > 55 {
                break
            }
            shortText = testText
        }
        
        return shortText.isEmpty ? String(text.prefix(55)) : shortText
    }
    
    var wordCount: Int {
        text.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.count
    }
    
    var isOptimalLength: Bool {
        let count = wordCount
        return isPoetic ? count >= 25 && count <= 40 : count >= 15 && count <= 25
    }
}

enum TimeOfDay: String, CaseIterable, Codable {
    case morning = "Morning"
    case afternoon = "Afternoon"
    case evening = "Evening"
    case night = "Night"
    
    nonisolated static var current: TimeOfDay {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return .morning
        case 12..<17: return .afternoon
        case 17..<21: return .evening
        default: return .night
        }
    }
    
    var promptAdjective: String {
        switch self {
        case .morning: return "energizing"
        case .afternoon: return "focusing"
        case .evening: return "calming"
        case .night: return "peaceful"
        }
    }
    
    var icon: String {
        switch self {
        case .morning: return "sunrise.fill"
        case .afternoon: return "sun.max.fill"
        case .evening: return "sunset.fill"
        case .night: return "moon.stars.fill"
        }
    }
}