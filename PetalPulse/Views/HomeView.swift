import SwiftUI

struct HomeView: View {
    @State private var affirmationGenerator = AffirmationGenerator.shared
    @State private var userPreferences = UserPreferences.shared
    @State private var showingMoodSelector = false
    @State private var showingSettings = false
    @State private var showingShareSheet = false
    @State private var affirmationFlipTrigger = false
    @State private var lastAffirmationId: UUID?
    @State private var headerAnimationOffset: CGFloat = -50
    @State private var cardsAnimationOffset: CGFloat = 50
    @State private var cardsOpacity: Double = 0
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection
                        .offset(y: headerAnimationOffset)
                        .opacity(headerAnimationOffset == 0 ? 1 : 0)
                        .animation(AnimationHelpers.springSmooth.delay(0.1), value: headerAnimationOffset)
                    
                    if userPreferences.shouldShowMoodCheckIn() {
                        moodCheckInPrompt
                            .offset(y: cardsAnimationOffset)
                            .opacity(cardsOpacity)
                            .animation(AnimationHelpers.springSmooth.delay(0.2), value: cardsAnimationOffset)
                    }
                    
                    mainAffirmationCard
                        .offset(y: cardsAnimationOffset)
                        .opacity(cardsOpacity)
                        .animation(AnimationHelpers.springSmooth.delay(0.3), value: cardsAnimationOffset)
                        .petalCardFlip(trigger: affirmationFlipTrigger)
                    
                    controlsSection
                        .offset(y: cardsAnimationOffset)
                        .opacity(cardsOpacity)
                        .animation(AnimationHelpers.springSmooth.delay(0.4), value: cardsAnimationOffset)
                    
                    themeSection
                        .offset(y: cardsAnimationOffset)
                        .opacity(cardsOpacity)
                        .animation(AnimationHelpers.springSmooth.delay(0.5), value: cardsAnimationOffset)
                    
                    if userPreferences.isPoeticModeEnabled {
                        poeticModeSection
                            .offset(y: cardsAnimationOffset)
                            .opacity(cardsOpacity)
                            .animation(AnimationHelpers.springSmooth.delay(0.6), value: cardsAnimationOffset)
                    }
                }
                .padding(20)
            }
            .background(enhancedBackground)
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showingMoodSelector) {
            MoodSelectorSheet()
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showingShareSheet) {
            if let affirmation = affirmationGenerator.currentAffirmation {
                ShareSheet(items: [affirmationGenerator.getShareableText()])
            }
        }
        .onAppear {
            affirmationGenerator.handleAppLaunch()
            startIntroAnimations()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            affirmationGenerator.performDailyRotation()
        }
        .onChange(of: affirmationGenerator.currentAffirmation?.id) { _, newId in
            if let newId = newId, newId != lastAffirmationId {
                triggerAffirmationChange()
                lastAffirmationId = newId
            }
        }
    }
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Typography.caption(greetingText)
                Typography.title(userPreferences.userName.isEmpty ? "Welcome to PetalPulse" : "Hello, \(userPreferences.userName)")
            }
            
            Spacer()
            
            HStack(spacing: 12) {
                IconButton(systemName: "face.smiling") {
                    showingMoodSelector = true
                }
                
                IconButton(systemName: "gear") {
                    showingSettings = true
                }
            }
        }
    }
    
    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        case 17..<21: return "Good Evening"
        default: return "Good Night"
        }
    }
    
    private var moodCheckInPrompt: some View {
        GlassCard(
            padding: 20,
            intensity: .medium,
            accentColor: ColorPalette.bloomPink
        ) {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "heart.fill")
                        .foregroundColor(ColorPalette.bloomPink)
                    Typography.body("How are you feeling today?")
                    Spacer()
                }
                
                PrimaryButton("Check In", style: .outlined) {
                    HapticManager.shared.buttonTap()
                    showingMoodSelector = true
                }
            }
        }
    }
    
    private var mainAffirmationCard: some View {
        GlassCard(
            padding: 32,
            intensity: .prominent,
            accentColor: affirmationGenerator.currentAffirmation.map { ColorPalette.themeColor(for: $0.theme) }
        ) {
            VStack(spacing: 20) {
                if let affirmation = affirmationGenerator.currentAffirmation {
                    VStack(spacing: 16) {
                        HStack {
                            Image(systemName: affirmation.theme.icon)
                                .foregroundColor(ColorPalette.themeColor(for: affirmation.theme))
                                .font(.system(size: 16, weight: .medium))
                            Typography.caption("Daily Petal")
                            Spacer()
                            if affirmation.isPoetic {
                                HStack(spacing: 4) {
                                    Image(systemName: "sparkles")
                                        .foregroundColor(ColorPalette.petalPurple)
                                    Typography.caption("Poetic")
                                        .foregroundColor(ColorPalette.petalPurple)
                                }
                            }
                        }
                        
                        Typography.affirmationText(affirmation.text)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .affirmationAccessibility(affirmation)
                            .shadow(color: Color.black.opacity(0.1), radius: 1, x: 0, y: 1)
                        
                        HStack {
                            Spacer()
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(ColorPalette.themeColor(for: affirmation.theme))
                                    .frame(width: 6, height: 6)
                                Typography.caption(affirmation.theme.rawValue)
                                    .fontWeight(.medium)
                            }
                            Spacer()
                        }
                    }
                } else {
                    VStack(spacing: 16) {
                        ProgressView()
                            .tint(ColorPalette.primaryAction)
                            .scaleEffect(1.2)
                        Typography.body("Loading your daily affirmation...")
                            .shimmerEffect()
                    }
                }
            }
        }
        .onTapGesture {
            HapticManager.shared.buttonTap()
            showingShareSheet = true
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Double tap to share this affirmation")
    }
    
    private var controlsSection: some View {
        HStack(spacing: 16) {
            IconButton(systemName: "chevron.left", size: 50) {
                HapticManager.shared.buttonTap()
                affirmationGenerator.previousAffirmation()
            }
            .navigationButtonAccessibility("Previous")
            
            Spacer()
            
            PrimaryButton("New Petal") {
                HapticManager.shared.petalRefresh()
                Task {
                    await affirmationGenerator.refreshAffirmation()
                }
            }
            .disabled(affirmationGenerator.isGenerating)
            .refreshButtonAccessibility(isGenerating: affirmationGenerator.isGenerating)
            
            Spacer()
            
            IconButton(systemName: "chevron.right", size: 50) {
                HapticManager.shared.buttonTap()
                affirmationGenerator.nextAffirmation()
            }
            .navigationButtonAccessibility("Next")
        }
    }
    
    private var themeSection: some View {
        GlassCard(padding: 20) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Typography.title2("Today's Theme")
                    Spacer()
                    Image(systemName: userPreferences.selectedTheme.icon)
                        .foregroundColor(ColorPalette.themeColor(for: userPreferences.selectedTheme))
                }
                
                Typography.bodySecondary(userPreferences.selectedTheme.description)
                
                NavigationLink(destination: ThemeSelectorView()) {
                    HStack {
                        Typography.body("Change Theme")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(ColorPalette.secondaryText)
                    }
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
    
    private var poeticModeSection: some View {
        GlassCard(padding: 20) {
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "sparkles")
                        .foregroundColor(ColorPalette.petalPurple)
                    Typography.title2("Poetic Mode")
                    Spacer()
                }
                
                Typography.bodySecondary("Generate a more lyrical, artistic affirmation")
                
                PrimaryButton("Create Poetic Affirmation", style: .outlined) {
                    HapticManager.shared.poeticModeActivated()
                    Task {
                        await affirmationGenerator.generatePoeticAffirmation()
                    }
                }
                .disabled(affirmationGenerator.isGenerating || !OpenAIService.shared.hasApiKey)
            }
        }
    }
    
    // MARK: - Animation Functions
    
    private func startIntroAnimations() {
        withAnimation(AnimationHelpers.springSmooth.delay(0.1)) {
            headerAnimationOffset = 0
        }
        
        withAnimation(AnimationHelpers.springSmooth.delay(0.2)) {
            cardsAnimationOffset = 0
            cardsOpacity = 1
        }
    }
    
    private func triggerAffirmationChange() {
        withAnimation(AnimationHelpers.springSubtle) {
            affirmationFlipTrigger.toggle()
        }
        
        HapticManager.shared.cardFlip()
    }
    
    private var enhancedBackground: some View {
        ZStack {
            LinearGradient(
                colors: [
                    ColorPalette.background,
                    ColorPalette.background.opacity(0.8),
                    ColorPalette.secondaryBackground
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            ParticleSystem(particleCount: 8)
                .allowsHitTesting(false)
                .opacity(0.3)
        }
        .ignoresSafeArea()
    }
}

struct MoodSelectorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedMood: Int = 0
    @State private var sheetAnimationOffset: CGFloat = 50
    @State private var sheetOpacity: Double = 0
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                VStack(spacing: 16) {
                    Typography.title("How are you feeling?")
                    Typography.bodySecondary("Your mood helps personalize today's affirmation")
                }
                .offset(y: sheetAnimationOffset)
                .opacity(sheetOpacity)
                .animation(AnimationHelpers.springSmooth.delay(0.1), value: sheetAnimationOffset)
                
                GlassCard(
                    padding: 20,
                    intensity: .medium,
                    accentColor: ColorPalette.bloomPink
                ) {
                    MoodSelector(selectedMood: $selectedMood)
                }
                .offset(y: sheetAnimationOffset)
                .opacity(sheetOpacity)
                .animation(AnimationHelpers.springSmooth.delay(0.2), value: sheetAnimationOffset)
                
                Spacer()
                
                PrimaryButton("Save Mood") {
                    HapticManager.shared.moodSelected()
                    UserPreferences.shared.addMoodEntry(selectedMood)
                    dismiss()
                }
                .offset(y: sheetAnimationOffset)
                .opacity(sheetOpacity)
                .animation(AnimationHelpers.springSmooth.delay(0.3), value: sheetAnimationOffset)
            }
            .padding(24)
            .background {
                LinearGradient(
                    colors: [
                        ColorPalette.background,
                        ColorPalette.secondaryBackground.opacity(0.8)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            }
            .navigationTitle("Mood Check-In")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Skip") {
                        HapticManager.shared.buttonTap()
                        dismiss()
                    }
                }
            }
            .onAppear {
                withAnimation(AnimationHelpers.springSmooth) {
                    sheetAnimationOffset = 0
                    sheetOpacity = 1
                }
            }
        }
    }
}

#Preview {
    HomeView()
}