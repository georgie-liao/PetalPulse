import SwiftUI

struct ColorPalette {
    static let petalPurple = Color(hex: "7C4DFF")
    static let bloomPink = Color(hex: "FF6FD8")
    static let leafMint = Color(hex: "2FD6C4")
    static let stemTeal = Color(hex: "0FB7A4")
    static let dawnSand = Color(hex: "F7F1E8")
    static let duskInk = Color(hex: "1B1B1E")
    static let softWhite = Color(hex: "FFFFFF")
    
    static let brandGradient = LinearGradient(
        gradient: Gradient(colors: [petalPurple, bloomPink]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let accentGradient = LinearGradient(
        gradient: Gradient(colors: [leafMint, stemTeal]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static var primaryAction: Color {
        leafMint
    }
    
    static var primaryActionPressed: Color {
        stemTeal
    }
    
    static var background: Color {
        Color(.systemBackground)
    }
    
    static var secondaryBackground: Color {
        dawnSand.opacity(0.3)
    }
    
    static var text: Color {
        Color(.label)
    }
    
    static var secondaryText: Color {
        Color(.secondaryLabel)
    }
    
    static var cardBackground: Color {
        softWhite.opacity(0.1)
    }
    
    static var glassStroke: Color {
        softWhite.opacity(0.12)
    }
    
    static func moodColor(for mood: Int) -> Color {
        switch mood {
        case -2: return Color(.systemRed)
        case -1: return Color(.systemOrange)
        case 0: return Color(.systemYellow)
        case 1: return leafMint
        case 2: return petalPurple
        default: return Color(.systemGray)
        }
    }
    
    static func themeColor(for theme: AffirmationTheme) -> Color {
        switch theme {
        case .gratitude: return Color(.systemPink)
        case .confidence: return petalPurple
        case .focus: return Color(.systemBlue)
        case .joy: return Color(.systemYellow)
        case .peace: return leafMint
        case .strength: return Color(.systemOrange)
        case .hope: return bloomPink
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}