# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

PetalPulse is a beautiful iOS AI Daily Affirmation Widget app featuring personalized affirmations powered by OpenAI's GPT-4o models. The app implements Apple's Liquid Glass design language with sophisticated animations, haptic feedback, and comprehensive widget support for Home Screen (Small/Medium) and Lock Screen (iOS 16+).

### Key Features
- **AI-Powered Affirmations**: Uses GPT-4o and GPT-4o-mini for intelligent, personalized daily affirmations
- **7 Themed Categories**: Gratitude, Confidence, Focus, Joy, Peace, Strength, Hope
- **Mood Tracking**: Emoji-based mood scale (-2 to +2) influences affirmation personalization
- **Tone Customization**: Dual sliders for energy level (Calm↔Energized) and communication style (Gentle↔Bold)
- **Poetic Mode**: Premium feature for lyrical, artistic affirmations using advanced AI
- **Liquid Glass Design**: Multi-layer glass effects with theme-based accent colors
- **Comprehensive Animations**: Intro animations, card flips, shimmer effects, and particle systems
- **Advanced Haptic Feedback**: Context-aware haptic patterns throughout the interface
- **Widget Support**: Native iOS widgets for Home Screen and Lock Screen with personalized greetings
- **Privacy-First**: Local storage, secure keychain API key management, no user data collection

## Build Commands

```bash
# Build the project
xcodebuild -project PetalPulse.xcodeproj -scheme PetalPulse build -destination 'platform=iOS Simulator,name=iPhone 17'

# Clean and build
xcodebuild -project PetalPulse.xcodeproj -scheme PetalPulse clean build -destination 'platform=iOS Simulator,name=iPhone 17'

# Build for testing
xcodebuild -project PetalPulse.xcodeproj -scheme PetalPulse build-for-testing -destination 'platform=iOS Simulator,name=iPhone 17'

# Check for compilation errors quickly
find . -name "*.swift" | head -10 | xargs swiftc -parse
```

## Architecture Overview

### Core Data Flow
The app follows a centralized data management pattern with three key singleton managers:

1. **UserPreferences** - Handles all user settings using App Groups (`group.com.georgeliao.petalpulse`)
2. **SharedDataManager** - Manages affirmation caching and widget data sharing via App Groups
3. **OpenAIService** - Handles AI generation with secure keychain storage for API keys

### App Groups Integration
Critical for widget functionality - the app group `group.com.georgeliao.petalpulse` enables data sharing between:
- Main app (PetalPulse target)
- Widget extension (PetalPulseWidget target)
- Background refresh operations

### Key Architectural Patterns

**Singleton Services**: All major services use the singleton pattern with `.shared` instances for consistent state management across the app and widgets.

**Observable Architecture**: Uses SwiftUI's `@Observable` (UserPreferences) and Combine's `ObservableObject` (SharedDataManager, OpenAIService) for reactive UI updates.

**Background Generation**: Implements `BGTaskScheduler` for automatic affirmation cache refresh, ensuring widgets always have fresh content.

## Project Structure

```
PetalPulse/
├── Models/
│   ├── Affirmation.swift        # Core affirmation model with theme/mood context
│   ├── Theme.swift             # 7 themed categories with tone settings
│   └── UserPreferences.swift   # Observable user settings and mood tracking
├── Services/
│   ├── OpenAIService.swift     # GPT-4o integration with secure keychain storage
│   ├── AffirmationGenerator.swift # Core affirmation logic and caching
│   ├── SharedDataManager.swift # App Group data sharing for widgets
│   ├── HapticManager.swift     # Advanced haptic feedback system
│   ├── BackgroundTaskManager.swift # BGTaskScheduler for cache refresh
│   ├── DeepLinkHandler.swift   # Widget and notification deep linking
│   └── AccessibilityHelper.swift # VoiceOver and accessibility support
├── Design/
│   ├── ColorPalette.swift      # Brand colors and theme-based palettes
│   ├── Typography.swift        # Consistent text styles and sizing
│   ├── LiquidGlassModifier.swift # Multi-layer glass effects system
│   └── AnimationHelpers.swift  # Card flips, shimmer, particle systems
├── Views/
│   ├── HomeView.swift          # Main interface with animated intro
│   ├── SettingsView.swift      # Configuration and API key management
│   └── ThemeSelectorView.swift # Theme selection interface
└── Views/Components/
    ├── MoodSelector.swift      # Emoji-based mood selection
    └── ShareSheet.swift        # Native iOS share integration

PetalPulseWidget/
├── Providers/
│   ├── AffirmationProvider.swift    # Timeline provider for all widgets
│   └── AffirmationIntent.swift      # Widget configuration intents
└── Views/
    ├── SmallWidgetView.swift        # Compact Home Screen widget
    ├── MediumWidgetView.swift       # Detailed Home Screen widget
    └── LockScreenWidgetView.swift   # iOS 16+ Lock Screen widget
```

## Key Technical Considerations

### Data Persistence Strategy
- **UserDefaults with App Groups** for settings and cached affirmations
- **Keychain** for secure API key storage  
- **No Core Data** - intentionally simple for widget compatibility

### Actor Isolation
When modifying models or services, be aware of:
- Use `nonisolated` for properties/methods accessed from widgets
- `TimeOfDay.current` and `ToneSettings.init` are marked `nonisolated`
- Background operations use `@unchecked Sendable` for Operation subclasses

### Widget Refresh Mechanism
Widgets update through:
1. SharedDataManager publishes changes
2. WidgetCenter.shared.reloadAllTimelines() called automatically
3. AffirmationProvider reads from App Group UserDefaults

### OpenAI Integration
- **Updated Models**: Uses GPT-4o-mini (batch generation) and GPT-4o (poetic mode) for enhanced quality
- **Smart Prompting**: Context-aware prompts incorporating mood, theme, time of day, and user preferences
- **Robust Error Handling**: Rate limiting, network errors, and API key validation
- **Secure Storage**: API keys stored in iOS Keychain with proper encryption

### Animation & Haptic System
- **Intro Animations**: Staggered entrance effects for smooth app launch experience
- **Card Animations**: 3D flip effects when affirmations change with opacity/scale transitions
- **Haptic Feedback**: Context-aware patterns (button taps, petal refresh, poetic mode activation)
- **Particle System**: Background aesthetic elements respecting accessibility preferences
- **Performance**: Animations respect `accessibilityReduceMotion` for inclusive design

### Design System Enhancements
- **Liquid Glass Evolution**: Multi-layer glass effects with intensity levels (subtle, medium, prominent)
- **Theme Integration**: Glass cards adapt accent colors based on current affirmation theme
- **Accessibility**: High contrast mode support and reduced transparency options
- **Brand Consistency**: Unified color palette with semantic color roles

## Development Workflow

### Adding New Themes
1. Add case to `AffirmationTheme` enum in `Models/Theme.swift`
2. Update `icon`, `description`, and `promptKeywords` computed properties
3. Add color mapping in `ColorPalette.themeColor(for:)`

### Modifying Widget Appearance
Widget views automatically use App Group data. When changing widget UI:
1. Update views in `PetalPulseWidget/Views/`
2. Test with `#Preview` macros included in each widget view
3. Reload widgets: `WidgetCenter.shared.reloadAllTimelines()`

### API Key Management
API keys are stored in Keychain with service identifier `"openai_api_key"`. The OpenAIService handles all keychain operations - never access keychain directly from other components.

## Important Dependencies

- **No external package dependencies** - uses only iOS system frameworks
- **Combine** - required for ObservableObject publishers
- **WidgetKit** - for Home Screen and Lock Screen widgets  
- **BackgroundTasks** - for automatic cache refresh
- **Security** - for keychain API key storage

## Testing Notes

The project currently has no formal test targets. When adding tests:
- Mock OpenAI service responses for consistent testing
- Test App Group data sharing between targets
- Verify widget timeline generation with various data states
- Test background refresh scheduling and execution