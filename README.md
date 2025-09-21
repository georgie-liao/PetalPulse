# 🌸 PetalPulse - AI Daily Affirmation Widget

A beautiful iOS app that delivers personalized AI-powered daily affirmations through stunning Home Screen and Lock Screen widgets. Built with SwiftUI, powered by OpenAI's GPT-4o models, and designed with Apple's Liquid Glass aesthetic.

![iOS](https://img.shields.io/badge/iOS-26.0+-blue.svg)
![Swift](https://img.shields.io/badge/Swift-5.0+-orange.svg)
![SwiftUI](https://img.shields.io/badge/SwiftUI-Framework-green.svg)
![OpenAI](https://img.shields.io/badge/OpenAI-GPT--4o-purple.svg)

## ✨ Key Features

### 🤖 AI-Powered Personalization
- **Advanced AI Models**: GPT-4o for poetic mode, GPT-4o-mini for daily generation
- **Context-Aware**: Incorporates mood, time of day, and personal preferences
- **Smart Prompting**: Sophisticated prompt engineering for meaningful affirmations
- **Batch Generation**: Creates 30 affirmations at once for optimal performance

### 🎨 Liquid Glass Design
- **Multi-Layer Glass Effects**: Subtle, medium, and prominent intensity levels
- **Theme-Based Accents**: Glass cards adapt colors based on affirmation themes
- **Accessibility Support**: Respects reduce transparency and motion settings
- **Particle Systems**: Subtle background animations for enhanced aesthetics

### 📱 Comprehensive Widget Support
- **Home Screen Widgets**: Small and Medium sizes with personalized greetings
- **Lock Screen Widgets**: iOS 16+ support with one-liner affirmations
- **Live Updates**: Automatic daily rotation and background refresh
- **Deep Linking**: Tap widgets to open specific themes or settings

### 🎭 7 Curated Themes
- **Gratitude** 🙏 - Appreciation and thankfulness
- **Confidence** 💪 - Self-assurance and empowerment
- **Focus** 🎯 - Clarity and concentration
- **Joy** 😊 - Happiness and positivity
- **Peace** ☮️ - Calm and serenity
- **Strength** 🔥 - Resilience and determination
- **Hope** 🌟 - Optimism and possibility

### 🎚️ Tone Customization
- **Energy Slider**: Calm ↔ Energized (adapts to time of day)
- **Communication Style**: Gentle ↔ Bold (matches personality preferences)
- **Mood Integration**: Emoji-based mood tracking influences affirmation tone
- **Time Awareness**: Morning energy vs. evening reflection

### ✨ Premium Features
- **Poetic Mode**: Lyrical, artistic affirmations with rich metaphors (25-40 words)
- **Advanced Haptics**: Context-aware haptic feedback patterns
- **Personalized Greetings**: Custom names and time-based salutations
- **Celebration Patterns**: Special haptic sequences for achievements

## 🏗️ App Architecture

### Core Design Patterns

**Singleton Services**: Centralized state management with `.shared` instances
```swift
UserPreferences.shared     // Observable user settings
SharedDataManager.shared   // App Group data coordination
OpenAIService.shared      // AI generation and API management
HapticManager.shared      // Haptic feedback orchestration
```

**Observable Architecture**: Reactive UI updates using SwiftUI's modern patterns
```swift
@Observable class UserPreferences    // SwiftUI's new observation system
@ObservableObject OpenAIService     // Combine-based publishers
```

**App Groups Integration**: Seamless data sharing between app and widgets
```swift
App Group: group.com.georgeliao.petalpulse
├── UserDefaults sharing for cached affirmations
├── Widget timeline synchronization
└── Background refresh coordination
```

### Data Flow Architecture

```mermaid
graph TD
    A[User Interaction] --> B[AffirmationGenerator]
    B --> C[OpenAI Service]
    C --> D[SharedDataManager]
    D --> E[App Group Storage]
    E --> F[Widget Timeline]
    
    G[Background Tasks] --> H[Cache Refresh]
    H --> D
    
    I[User Preferences] --> J[Mood Tracking]
    J --> B
```

### Service Layer Details

#### OpenAI Integration
```swift
class OpenAIService: ObservableObject {
    // Model Selection Logic
    let model = isPoetic ? "gpt-4o" : "gpt-4o-mini"
    
    // Context-Aware Prompting
    func buildPrompt(theme: AffirmationTheme, 
                    mood: Int?, 
                    timeOfDay: TimeOfDay,
                    toneSettings: ToneSettings) -> String
    
    // Secure Storage
    private var apiKey: String? { keychain access }
}
```

#### Animation System
```swift
struct AnimationHelpers {
    static let springSmooth = Animation.spring(response: 0.4, dampingFraction: 0.8)
    static let petalFlip = Animation.spring(response: 0.8, dampingFraction: 0.6)
}

// Custom Modifiers
struct PetalCardFlip: ViewModifier // 3D flip effects
struct ShimmerEffect: ViewModifier  // Loading animations
struct ParticleSystem: View         // Background aesthetics
```

#### Haptic Feedback System
```swift
class HapticManager {
    func petalRefresh()         // Double-tap pattern for affirmation refresh
    func poeticModeActivated()  // Special sequence for premium features
    func cardFlip()            // Subtle feedback for state changes
    func celebrationPattern()   // Success acknowledgment
}
```

## 🗂️ Project Structure

```
PetalPulse/
├── 📱 Main App Target
│   ├── 🎯 Models/
│   │   ├── Affirmation.swift        # Core data model with UUID, theme, mood context
│   │   ├── Theme.swift             # 7-theme enum with icons, colors, keywords
│   │   └── UserPreferences.swift   # @Observable settings with App Group storage
│   ├── ⚙️ Services/
│   │   ├── OpenAIService.swift     # GPT-4o integration with keychain security
│   │   ├── AffirmationGenerator.swift # Business logic, caching, daily rotation
│   │   ├── SharedDataManager.swift # App Group coordination and widget updates
│   │   ├── HapticManager.swift     # Advanced haptic feedback patterns
│   │   ├── BackgroundTaskManager.swift # BGTaskScheduler for cache refresh
│   │   ├── DeepLinkHandler.swift   # Widget and notification deep linking
│   │   └── AccessibilityHelper.swift # VoiceOver and inclusive design
│   ├── 🎨 Design/
│   │   ├── ColorPalette.swift      # Brand colors + theme-specific palettes
│   │   ├── Typography.swift        # Semantic text styles and dynamic sizing
│   │   ├── LiquidGlassModifier.swift # Multi-layer glass effect system
│   │   └── AnimationHelpers.swift  # Card flips, shimmer, particle systems
│   ├── 🖼️ Views/
│   │   ├── HomeView.swift          # Main interface with intro animations
│   │   ├── SettingsView.swift      # API key setup and preferences
│   │   └── ThemeSelectorView.swift # Theme browsing and selection
│   └── 🧩 Views/Components/
│       ├── MoodSelector.swift      # Emoji-based mood input (-2 to +2)
│       └── ShareSheet.swift        # Native iOS sharing integration
│
├── 📲 Widget Extension Target
│   ├── 🔄 Providers/
│   │   ├── AffirmationProvider.swift    # Timeline provider for all widget sizes
│   │   └── AffirmationIntent.swift      # Widget configuration intents (future)
│   └── 🖼️ Views/
│       ├── SmallWidgetView.swift        # Compact 2x2 Home Screen widget
│       ├── MediumWidgetView.swift       # Detailed 4x2 Home Screen widget
│       └── LockScreenWidgetView.swift   # iOS 16+ Lock Screen circular widget
│
└── 📋 Configuration
    ├── Info.plist                  # App capabilities and permissions
    ├── PetalPulse.entitlements    # App Groups, Keychain access
    └── CLAUDE.md                  # Development guidance for AI assistants
```

## 🛠️ Technical Implementation

### Widget Timeline Management
```swift
struct AffirmationProvider: TimelineProvider {
    func timeline(for configuration: ConfigurationIntent, 
                 in context: Context, 
                 completion: @escaping (Timeline<AffirmationEntry>) -> ()) {
        
        // Load from App Group UserDefaults
        let cachedAffirmations = SharedDataManager.shared.getCachedAffirmations()
        
        // Create timeline entries for next 24 hours
        let entries = createTimelineEntries(from: cachedAffirmations)
        
        // Update policy: Refresh daily at midnight
        let timeline = Timeline(entries: entries, policy: .after(nextMidnight))
        completion(timeline)
    }
}
```

### Background Refresh System
```swift
class BackgroundTaskManager {
    private let identifier = "com.georgeliao.petalpulse.refresh"
    
    func scheduleAppRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: identifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 24 * 60 * 60) // 24 hours
        
        try? BGTaskScheduler.shared.submit(request)
    }
    
    func handleBackgroundRefresh(task: BGAppRefreshTask) {
        task.expirationHandler = { task.setTaskCompleted(success: false) }
        
        // Refresh affirmation cache
        AffirmationGenerator.shared.performBackgroundRefresh { success in
            task.setTaskCompleted(success: success)
        }
    }
}
```

### Liquid Glass Implementation
```swift
struct LiquidGlassBackground: ViewModifier {
    enum GlassIntensity {
        case subtle    // .ultraThinMaterial, 5% overlay
        case medium    // .thinMaterial, 8% overlay
        case prominent // .regularMaterial, 12% overlay
    }
    
    func body(content: Content) -> some View {
        content.background {
            ZStack {
                // Base glass layer
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(intensity.material)
                
                // Theme-based accent overlay
                if let accentColor = accentColor {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(LinearGradient(
                            colors: [
                                accentColor.opacity(intensity.overlayOpacity),
                                accentColor.opacity(intensity.overlayOpacity * 0.3)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                }
                
                // Multi-layer glass stroke
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(glassBorderGradient, lineWidth: strokeWidth)
            }
        }
    }
}
```

## 🚀 Getting Started

### Prerequisites
- Xcode 15.0+
- iOS 26.0+ deployment target
- OpenAI API key (for AI-powered affirmations)

### Setup Instructions

1. **Clone the Repository**
   ```bash
   git clone https://github.com/yourusername/PetalPulse.git
   cd PetalPulse
   ```

2. **Open in Xcode**
   ```bash
   open PetalPulse.xcodeproj
   ```

3. **Configure App Group**
   - Ensure App Group capability is enabled: `group.com.georgeliao.petalpulse`
   - Update bundle identifiers if needed

4. **Build and Run**
   ```bash
   # Command line build
   xcodebuild -scheme PetalPulse -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build
   
   # Or use Xcode's build button (⌘+B)
   ```

5. **API Key Setup**
   - Launch the app
   - Navigate to Settings
   - Enter your OpenAI API key
   - Key is securely stored in iOS Keychain

### Widget Installation
1. Long press on Home Screen
2. Tap the "+" button
3. Search for "PetalPulse"
4. Choose Small or Medium widget size
5. Add to Home Screen

For Lock Screen widgets (iOS 16+):
1. Long press Lock Screen
2. Tap "Customize"
3. Select "Lock Screen"
4. Add PetalPulse widget

## 🧪 Development Workflow

### Adding New Themes
```swift
// 1. Extend AffirmationTheme enum
enum AffirmationTheme: String, CaseIterable {
    case gratitude = "Gratitude"
    case confidence = "Confidence"
    case focus = "Focus"
    case joy = "Joy"
    case peace = "Peace"
    case strength = "Strength"
    case hope = "Hope"
    case newTheme = "New Theme" // Add here
}

// 2. Update computed properties
var icon: String {
    switch self {
    case .newTheme: return "star.fill"
    // ... other cases
    }
}

// 3. Add color mapping
static func themeColor(for theme: AffirmationTheme) -> Color {
    switch theme {
    case .newTheme: return .orange
    // ... other cases
    }
}
```

### Customizing Animations
```swift
// Create new animation presets
extension AnimationHelpers {
    static let customSpring = Animation.spring(
        response: 0.6,
        dampingFraction: 0.7,
        blendDuration: 0.1
    )
}

// Apply to views
.animation(AnimationHelpers.customSpring, value: animationTrigger)
```

### Widget Debugging
```swift
// Reload all widget timelines
WidgetCenter.shared.reloadAllTimelines()

// Reload specific widget kind
WidgetCenter.shared.reloadTimelines(ofKind: "AffirmationWidget")

// Check widget data in Simulator
// Settings > Developer > Display Recent Timelines
```

## 🎨 Design System

### Color Palette
```swift
struct ColorPalette {
    // Brand Colors
    static let petalPurple = Color(hex: "#7C4DFF")  // Primary brand
    static let bloomPink = Color(hex: "#FF6FD8")    // Accent pink
    static let leafMint = Color(hex: "#2FD6C4")     // Success/nature
    static let sunriseYellow = Color(hex: "#FFD54F") // Energy/joy
    
    // Semantic Colors
    static let primaryAction = petalPurple
    static let background = Color(.systemBackground)
    static let text = Color(.label)
    static let secondaryText = Color(.secondaryLabel)
}
```

### Typography Scale
```swift
struct Typography {
    static func title(_ text: String) -> Text {
        Text(text)
            .font(.system(size: 28, weight: .bold, design: .rounded))
            .foregroundColor(ColorPalette.text)
    }
    
    static func affirmationText(_ text: String) -> Text {
        Text(text)
            .font(.system(size: 18, weight: .medium, design: .rounded))
            .lineSpacing(4)
            .multilineTextAlignment(.center)
    }
}
```

### Glass Effect Usage
```swift
// Basic glass card
GlassCard(padding: 20) {
    VStack {
        Text("Content")
    }
}

// Prominent glass with theme accent
GlassCard(
    padding: 32,
    intensity: .prominent,
    accentColor: ColorPalette.themeColor(for: .confidence)
) {
    VStack {
        Text("Featured content")
    }
}
```

## 🔒 Privacy & Security

### Data Protection
- **Local Storage**: All affirmations cached locally using UserDefaults
- **No Analytics**: Zero user tracking or data collection
- **Secure API Keys**: OpenAI keys stored in iOS Keychain with encryption
- **App Group Isolation**: Widget data sharing uses sandboxed App Groups

### Permissions
- **No Location**: App doesn't request location access
- **No Contacts**: No contact information accessed
- **No Camera**: No camera permissions required
- **Background Refresh**: Optional for automatic affirmation updates

## 🧪 Testing Strategy

### Manual Testing Checklist
- [ ] **Widget Installation**: Home Screen and Lock Screen widgets install correctly
- [ ] **API Integration**: OpenAI API calls succeed with valid key
- [ ] **Mood Tracking**: Mood selection influences affirmation content
- [ ] **Theme Switching**: All 7 themes generate appropriate affirmations
- [ ] **Background Refresh**: Cache updates in background without user action
- [ ] **Accessibility**: VoiceOver navigation works throughout app
- [ ] **Haptic Feedback**: Haptic patterns play on supported devices
- [ ] **Animation Performance**: Smooth animations on target devices

### Widget Testing
```bash
# Simulator widget debugging
xcrun simctl launch booted com.apple.springboard

# Check widget timeline data
# iOS Simulator > Device > Settings > Developer > Display Recent Timelines
```

## 📱 Device Compatibility

### Minimum Requirements
- **iOS**: 26.0+
- **Device**: iPhone 12 and newer
- **Storage**: 50MB available space
- **Network**: Internet connection for AI generation

### Optimized Experience
- **iPhone 17 Pro**: Full feature set with ProMotion animations
- **iOS 26**: Latest widget capabilities and Lock Screen integration
- **5G/WiFi**: Fastest AI generation performance

### Widget Support Matrix
| Widget Type | Size | iOS Version | Description |
|-------------|------|-------------|-------------|
| Home Screen Small | 2x2 | iOS 14+ | Compact affirmation display |
| Home Screen Medium | 4x2 | iOS 14+ | Detailed affirmation with theme |
| Lock Screen Circular | 1x1 | iOS 16+ | Quick affirmation access |

## 🛣️ Roadmap

### Completed Features ✅
- [x] Core affirmation generation with GPT-4o
- [x] 7 themed categories with mood integration
- [x] Liquid Glass design system implementation
- [x] Home Screen and Lock Screen widgets
- [x] Advanced animation and haptic systems
- [x] Secure API key management
- [x] Background refresh and caching

### In Progress 🚧
- [ ] Widget configuration with IntentConfiguration
- [ ] Enhanced personalization options

### Planned Features 🗓️
- [ ] **Onboarding Flow**: Welcome experience and API key setup guidance
- [ ] **Affirmation History**: Track favorite affirmations and mood correlations
- [ ] **Insights Dashboard**: Mood trends and affirmation effectiveness analytics
- [ ] **Performance Optimization**: Memory usage and animation performance improvements
- [ ] **Accessibility Enhancements**: Enhanced VoiceOver support and visual accessibility
- [ ] **Apple Watch Support**: Complications and standalone watchOS app
- [ ] **Siri Integration**: Voice-activated affirmation requests
- [ ] **Focus Mode Integration**: Context-aware affirmations based on Focus modes
- [ ] **Notification Center Widget**: Quick access from Today view
- [ ] **Shortcuts Support**: Automation integration with Apple Shortcuts

## 🤝 Contributing

### Development Setup
1. Fork the repository
2. Create feature branch: `git checkout -b feature/amazing-feature`
3. Follow existing code style and patterns
4. Test on multiple device sizes
5. Submit pull request with detailed description

### Code Style Guidelines
- Use SwiftUI best practices and modern Swift syntax
- Follow existing naming conventions
- Add comments for complex business logic
- Ensure accessibility compliance
- Test animations on slower devices

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **OpenAI** for GPT-4o models powering intelligent affirmations
- **Apple** for SwiftUI, WidgetKit, and design inspiration
- **iOS Design Community** for Liquid Glass design patterns
- **Beta Testers** for feedback and bug reports

---

**PetalPulse** - Blooming positivity, one affirmation at a time 🌸

For support or questions, please create an issue in this repository or contact the development team.