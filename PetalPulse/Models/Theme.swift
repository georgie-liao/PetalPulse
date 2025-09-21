import Foundation

enum AffirmationTheme: String, CaseIterable, Codable {
    case gratitude = "Gratitude"
    case confidence = "Confidence"
    case focus = "Focus"
    case joy = "Joy"
    case peace = "Peace"
    case strength = "Strength"
    case hope = "Hope"
    
    var icon: String {
        switch self {
        case .gratitude: return "heart.fill"
        case .confidence: return "star.fill"
        case .focus: return "target"
        case .joy: return "sun.max.fill"
        case .peace: return "leaf.fill"
        case .strength: return "mountain.2.fill"
        case .hope: return "sunrise.fill"
        }
    }
    
    var description: String {
        switch self {
        case .gratitude: return "Cultivate appreciation for life's blessings"
        case .confidence: return "Build self-assurance and inner strength"
        case .focus: return "Enhance clarity and concentration"
        case .joy: return "Embrace happiness and positivity"
        case .peace: return "Find tranquility and calm"
        case .strength: return "Develop resilience and determination"
        case .hope: return "Nurture optimism and faith in the future"
        }
    }
    
    var promptKeywords: [String] {
        switch self {
        case .gratitude: return ["grateful", "blessed", "appreciate", "thankful", "abundance"]
        case .confidence: return ["confident", "capable", "strong", "believe", "worthy"]
        case .focus: return ["focused", "clear", "determined", "mindful", "present"]
        case .joy: return ["joyful", "happy", "radiant", "bright", "cheerful"]
        case .peace: return ["peaceful", "calm", "serene", "tranquil", "centered"]
        case .strength: return ["strong", "resilient", "powerful", "courageous", "unbreakable"]
        case .hope: return ["hopeful", "optimistic", "bright", "faith", "possibility"]
        }
    }
}

struct ToneSettings: Codable, Equatable, Sendable {
    var energyLevel: Double = 0.0
    var boldnessLevel: Double = 0.0
    
    nonisolated init(energyLevel: Double = 0.0, boldnessLevel: Double = 0.0) {
        self.energyLevel = max(-1.0, min(1.0, energyLevel))
        self.boldnessLevel = max(-1.0, min(1.0, boldnessLevel))
    }
    
    var energyDescription: String {
        energyLevel < -0.3 ? "Calm" : energyLevel > 0.3 ? "Energized" : "Balanced"
    }
    
    var boldnessDescription: String {
        boldnessLevel < -0.3 ? "Gentle" : boldnessLevel > 0.3 ? "Bold" : "Balanced"
    }
}