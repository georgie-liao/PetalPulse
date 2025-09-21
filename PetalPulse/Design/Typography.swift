import SwiftUI

struct Typography {
    static let serifFamily = "New York"
    static let roundedFamily = "SF Pro Rounded"
    
    static func headline(_ text: String) -> some View {
        Text(text)
            .font(.custom(serifFamily, size: 28, relativeTo: .largeTitle))
            .fontWeight(.semibold)
            .foregroundColor(ColorPalette.text)
    }
    
    static func title(_ text: String) -> some View {
        Text(text)
            .font(.custom(serifFamily, size: 24, relativeTo: .title))
            .fontWeight(.semibold)
            .foregroundColor(ColorPalette.text)
    }
    
    static func title2(_ text: String) -> some View {
        Text(text)
            .font(.custom(serifFamily, size: 20, relativeTo: .title2))
            .fontWeight(.medium)
            .foregroundColor(ColorPalette.text)
    }
    
    static func body(_ text: String) -> some View {
        Text(text)
            .font(.system(.body, design: .rounded))
            .foregroundColor(ColorPalette.text)
    }
    
    static func bodySecondary(_ text: String) -> some View {
        Text(text)
            .font(.system(.body, design: .rounded))
            .foregroundColor(ColorPalette.secondaryText)
    }
    
    static func caption(_ text: String) -> some View {
        Text(text)
            .font(.system(.caption, design: .rounded))
            .foregroundColor(ColorPalette.secondaryText)
    }
    
    static func buttonLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(.headline, design: .rounded))
            .fontWeight(.medium)
    }
    
    static func affirmationText(_ text: String) -> some View {
        Text(text)
            .font(.custom(serifFamily, size: 18, relativeTo: .headline))
            .fontWeight(.medium)
            .foregroundColor(ColorPalette.text)
            .multilineTextAlignment(.center)
            .lineSpacing(4)
    }
    
    static func widgetHeadline(_ text: String) -> some View {
        Text(text)
            .font(.custom(serifFamily, size: 16, relativeTo: .headline))
            .fontWeight(.semibold)
            .foregroundColor(ColorPalette.text)
            .multilineTextAlignment(.center)
            .lineSpacing(2)
    }
    
    static func widgetSubheadline(_ text: String) -> some View {
        Text(text)
            .font(.custom(serifFamily, size: 14, relativeTo: .subheadline))
            .fontWeight(.medium)
            .foregroundColor(ColorPalette.text)
            .multilineTextAlignment(.center)
            .lineSpacing(2)
    }
    
    static func lockScreenWidget(_ text: String) -> some View {
        Text(text)
            .font(.system(.caption, design: .rounded))
            .fontWeight(.medium)
            .foregroundColor(.primary)
            .multilineTextAlignment(.center)
    }
}

extension Font {
    static func petalSerifTitle() -> Font {
        .custom("New York", size: 28, relativeTo: .largeTitle)
    }
    
    static func petalSerifHeadline() -> Font {
        .custom("New York", size: 20, relativeTo: .headline)
    }
    
    static func petalSerifBody() -> Font {
        .custom("New York", size: 16, relativeTo: .body)
    }
    
    static func petalRounded(_ style: Font.TextStyle) -> Font {
        .system(style, design: .rounded)
    }
}