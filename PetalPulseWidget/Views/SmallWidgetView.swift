import WidgetKit
import SwiftUI

struct SmallWidgetView: View {
    let entry: AffirmationProvider.Entry
    
    @Environment(\.widgetFamily) var family
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ZStack {
            enhancedWidgetBackground
            
            VStack(spacing: 6) {
                personalizedHeader
                
                Spacer(minLength: 2)
                
                enhancedAffirmationText
                
                Spacer(minLength: 2)
                
                themeIndicator
            }
            .padding(14)
        }
        .widgetURL(DeepLinkHandler.createWidgetURL())
        .accessibilityElement(children: .combine)
        .accessibilityLabel(AccessibilityHelper.widgetAccessibilityLabel(for: entry.affirmation))
    }
    
    private var enhancedWidgetBackground: some View {
        ZStack {
            // Base glass effect
            ContainerRelativeShape()
                .fill(.ultraThinMaterial)
            
            // Gradient overlay for depth
            ContainerRelativeShape()
                .fill(
                    LinearGradient(
                        colors: [
                            ColorPalette.themeColor(for: entry.affirmation.theme).opacity(0.15),
                            ColorPalette.themeColor(for: entry.affirmation.theme).opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Enhanced glass stroke
            ContainerRelativeShape()
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.3),
                            Color.white.opacity(0.1),
                            ColorPalette.themeColor(for: entry.affirmation.theme).opacity(0.2)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.0
                )
        }
    }
    
    private var personalizedHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                if let userName = getUserName(), !userName.isEmpty {
                    Text("Hello, \(userName)!")
                        .font(.system(.caption2, design: .rounded))
                        .fontWeight(.medium)
                        .foregroundColor(ColorPalette.themeColor(for: entry.affirmation.theme))
                        .lineLimit(1)
                }
                
                HStack(spacing: 3) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 8, weight: .medium))
                        .foregroundColor(ColorPalette.leafMint)
                    
                    Text("Daily Petal")
                        .font(.system(.caption2, design: .rounded))
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            if entry.affirmation.isPoetic {
                Image(systemName: "sparkles")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(ColorPalette.petalPurple)
            }
        }
    }
    
    private func getUserName() -> String? {
        let userDefaults = UserDefaults(suiteName: "group.com.georgeliao.petalpulse")
        return userDefaults?.string(forKey: "userName")
    }
    
    private var enhancedAffirmationText: some View {
        Text(entry.affirmation.shortForm)
            .font(.custom("New York", size: 15, relativeTo: .caption))
            .fontWeight(.semibold)
            .multilineTextAlignment(.center)
            .lineLimit(3)
            .minimumScaleFactor(0.75)
            .foregroundStyle(
                LinearGradient(
                    colors: [
                        Color.primary,
                        Color.primary.opacity(0.8)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .shadow(color: Color.black.opacity(0.1), radius: 1, x: 0, y: 1)
    }
    
    private var themeIndicator: some View {
        HStack(spacing: 4) {
            Image(systemName: entry.affirmation.theme.icon)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(ColorPalette.themeColor(for: entry.affirmation.theme))
            
            Text(entry.affirmation.theme.rawValue)
                .font(.system(.caption2, design: .rounded))
                .fontWeight(.medium)
                .foregroundColor(.secondary)
        }
    }
}

struct MediumWidgetView: View {
    let entry: AffirmationProvider.Entry
    
    @Environment(\.widgetFamily) var family
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ZStack {
            enhancedMediumBackground
            
            VStack(spacing: 16) {
                mediumPersonalizedHeader
                
                Spacer(minLength: 8)
                
                enhancedMediumAffirmationText
                
                Spacer(minLength: 8)
                
                enhancedBottomRow
            }
            .padding(20)
        }
        .widgetURL(DeepLinkHandler.createWidgetURL())
        .accessibilityElement(children: .combine)
        .accessibilityLabel(AccessibilityHelper.widgetAccessibilityLabel(for: entry.affirmation))
    }
    
    private var widgetBackground: some View {
        ContainerRelativeShape()
            .fill(.ultraThinMaterial)
            .overlay {
                ContainerRelativeShape()
                    .stroke(Color.white.opacity(0.12), lineWidth: 0.75)
            }
    }
    
    private var headerRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(ColorPalette.leafMint)
                    
                    Text("Daily Petal")
                        .font(.system(.caption, design: .rounded))
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                }
                
                Text(formattedTime)
                    .font(.system(.caption2, design: .rounded))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if entry.affirmation.isPoetic {
                VStack {
                    Image(systemName: "sparkles")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(ColorPalette.petalPurple)
                    Text("Poetic")
                        .font(.system(.caption2, design: .rounded))
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    private var affirmationText: some View {
        Text(entry.affirmation.text)
            .font(.custom("New York", size: 16, relativeTo: .subheadline))
            .fontWeight(.medium)
            .multilineTextAlignment(.center)
            .lineLimit(4)
            .minimumScaleFactor(0.8)
            .foregroundColor(.primary)
            .lineSpacing(2)
    }
    
    private var bottomRow: some View {
        HStack {
            HStack(spacing: 6) {
                Image(systemName: entry.affirmation.theme.icon)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(ColorPalette.themeColor(for: entry.affirmation.theme))
                
                Text(entry.affirmation.theme.rawValue)
                    .font(.system(.caption, design: .rounded))
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: 4) {
                Image(systemName: entry.affirmation.timeOfDay.icon)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.secondary)
                
                Text(entry.affirmation.timeOfDay.rawValue)
                    .font(.system(.caption2, design: .rounded))
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: entry.date)
    }
    
    // Enhanced Medium Widget Components
    
    private var enhancedMediumBackground: some View {
        ZStack {
            // Base glass effect
            ContainerRelativeShape()
                .fill(.ultraThinMaterial)
            
            // Theme-based gradient overlay
            ContainerRelativeShape()
                .fill(
                    LinearGradient(
                        colors: [
                            ColorPalette.themeColor(for: entry.affirmation.theme).opacity(0.12),
                            ColorPalette.themeColor(for: entry.affirmation.theme).opacity(0.03),
                            ColorPalette.leafMint.opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Enhanced glass stroke with gradient
            ContainerRelativeShape()
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.4),
                            Color.white.opacity(0.1),
                            ColorPalette.themeColor(for: entry.affirmation.theme).opacity(0.3),
                            Color.white.opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.2
                )
        }
    }
    
    private var mediumPersonalizedHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                if let userName = getUserName(), !userName.isEmpty {
                    Text(getPersonalizedGreeting(userName))
                        .font(.system(.caption, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(ColorPalette.themeColor(for: entry.affirmation.theme))
                        .lineLimit(1)
                }
                
                HStack(spacing: 4) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(ColorPalette.leafMint)
                    
                    Text("Daily Petal")
                        .font(.system(.caption, design: .rounded))
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                }
                
                Text(formattedTime)
                    .font(.system(.caption2, design: .rounded))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if entry.affirmation.isPoetic {
                VStack(spacing: 2) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(ColorPalette.petalPurple)
                    Text("Poetic")
                        .font(.system(.caption2, design: .rounded))
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    private var enhancedMediumAffirmationText: some View {
        Text(entry.affirmation.text)
            .font(.custom("New York", size: 18, relativeTo: .subheadline))
            .fontWeight(.semibold)
            .multilineTextAlignment(.center)
            .lineLimit(4)
            .minimumScaleFactor(0.7)
            .foregroundStyle(
                LinearGradient(
                    colors: [
                        Color.primary,
                        Color.primary.opacity(0.9)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .lineSpacing(3)
            .shadow(color: Color.black.opacity(0.1), radius: 1, x: 0, y: 1)
    }
    
    private var enhancedBottomRow: some View {
        HStack {
            HStack(spacing: 6) {
                Image(systemName: entry.affirmation.theme.icon)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(ColorPalette.themeColor(for: entry.affirmation.theme))
                
                Text(entry.affirmation.theme.rawValue)
                    .font(.system(.caption, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(ColorPalette.themeColor(for: entry.affirmation.theme).opacity(0.15))
            )
            
            Spacer()
            
            HStack(spacing: 4) {
                Image(systemName: entry.affirmation.timeOfDay.icon)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
                
                Text(entry.affirmation.timeOfDay.rawValue)
                    .font(.system(.caption2, design: .rounded))
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private func getPersonalizedGreeting(_ userName: String) -> String {
        let hour = Calendar.current.component(.hour, from: entry.date)
        let greeting = switch hour {
        case 5..<12: "Good morning"
        case 12..<17: "Good afternoon"
        case 17..<21: "Good evening"
        default: "Good night"
        }
        return "\(greeting), \(userName)!"
    }
    
    private func getUserName() -> String? {
        let userDefaults = UserDefaults(suiteName: "group.com.georgeliao.petalpulse")
        return userDefaults?.string(forKey: "userName")
    }
}

#Preview(as: .systemSmall) {
    PetalPulseWidget()
} timeline: {
    AffirmationEntry(
        date: .now,
        affirmation: Affirmation(
            text: "You are exactly where you need to be in this beautiful moment.",
            theme: .gratitude
        )
    )
}

#Preview(as: .systemMedium) {
    PetalPulseWidget()
} timeline: {
    AffirmationEntry(
        date: .now,
        affirmation: Affirmation(
            text: "Your resilience and strength shine brighter than any challenge you face today.",
            theme: .strength,
            isPoetic: true
        )
    )
}