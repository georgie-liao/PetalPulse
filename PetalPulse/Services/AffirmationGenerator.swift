import Foundation

@Observable
class AffirmationGenerator {
    static let shared = AffirmationGenerator()
    
    var isGenerating = false
    var lastError: String?
    var currentAffirmation: Affirmation?
    
    private let openAIService = OpenAIService.shared
    private let sharedDataManager = SharedDataManager.shared
    private let userPreferences = UserPreferences.shared
    
    private init() {
        loadCurrentAffirmation()
    }
    
    func loadCurrentAffirmation() {
        currentAffirmation = sharedDataManager.currentAffirmation
        
        if currentAffirmation == nil {
            currentAffirmation = createFallbackAffirmation()
        }
    }
    
    func refreshAffirmation() async {
        if sharedDataManager.shouldRefreshCache || sharedDataManager.needsNewBatch {
            await generateNewBatch()
        }
        
        await MainActor.run {
            currentAffirmation = sharedDataManager.getNextAffirmation()
            userPreferences.lastAffirmationRefresh = Date()
        }
    }
    
    func generatePoeticAffirmation() async {
        guard userPreferences.isPoeticModeEnabled else { return }
        
        await MainActor.run { isGenerating = true }
        
        if let poeticAffirmation = await sharedDataManager.generatePoeticAffirmation() {
            await MainActor.run {
                currentAffirmation = poeticAffirmation
                isGenerating = false
            }
        } else {
            await MainActor.run {
                lastError = "Failed to generate poetic affirmation"
                isGenerating = false
            }
        }
    }
    
    func nextAffirmation() {
        currentAffirmation = sharedDataManager.getNextAffirmation()
        userPreferences.lastAffirmationRefresh = Date()
        
        if sharedDataManager.needsNewBatch {
            Task {
                await generateNewBatch()
            }
        }
    }
    
    func previousAffirmation() {
        currentAffirmation = sharedDataManager.getPreviousAffirmation()
    }
    
    private func generateNewBatch() async {
        guard openAIService.hasApiKey else {
            await MainActor.run {
                lastError = "OpenAI API key required"
            }
            return
        }
        
        await MainActor.run { isGenerating = true }
        
        do {
            let affirmations = try await openAIService.generateAffirmations(
                count: 30,
                theme: userPreferences.selectedTheme,
                toneSettings: userPreferences.toneSettings,
                userName: userPreferences.userName.isEmpty ? nil : userPreferences.userName,
                mood: userPreferences.shouldShowMoodCheckIn() ? nil : userPreferences.currentMood,
                timeOfDay: .current,
                isPoetic: false
            )
            
            await MainActor.run {
                sharedDataManager.saveAffirmations(affirmations)
                isGenerating = false
                lastError = nil
            }
            
        } catch {
            await MainActor.run {
                lastError = error.localizedDescription
                isGenerating = false
            }
        }
    }
    
    func performDailyRotation() {
        sharedDataManager.rotateToNewAffirmation()
        loadCurrentAffirmation()
    }
    
    private func createFallbackAffirmation() -> Affirmation {
        let fallbackTexts = [
            "Today is a new beginning filled with endless possibilities.",
            "You have everything within you to create the life you desire.",
            "Your journey is unique and beautiful in its own way.",
            "Each step you take brings you closer to your dreams.",
            "You are worthy of love, success, and happiness."
        ]
        
        let randomText = fallbackTexts.randomElement() ?? fallbackTexts[0]
        
        return Affirmation(
            text: randomText,
            theme: userPreferences.selectedTheme,
            timeOfDay: .current,
            isFromCache: false
        )
    }
    
    func getShareableText() -> String {
        guard let affirmation = currentAffirmation else {
            return "Daily affirmation from PetalPulse"
        }
        
        var shareText = affirmation.text
        
        if !userPreferences.userName.isEmpty {
            shareText = shareText.replacingOccurrences(of: "You", with: userPreferences.userName)
                .replacingOccurrences(of: "you", with: userPreferences.userName.lowercased())
        }
        
        shareText += "\n\n🌸 From PetalPulse"
        
        return shareText
    }
    
    var hasContent: Bool {
        return currentAffirmation != nil
    }
    
    var cacheStatus: String {
        let cached = sharedDataManager.cachedAffirmations.count
        let remaining = max(0, cached - sharedDataManager.currentAffirmationIndex)
        return "\(remaining) affirmations remaining"
    }
}

extension AffirmationGenerator {
    func handleAppLaunch() {
        performDailyRotation()
        
        if sharedDataManager.shouldRefreshCache {
            Task {
                await generateNewBatch()
            }
        }
    }
    
    func handleBackground() {
        sharedDataManager.scheduleBackgroundRefresh()
    }
}