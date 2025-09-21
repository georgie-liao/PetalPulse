import Foundation
import WidgetKit
import Combine

class SharedDataManager: ObservableObject {
    static let shared = SharedDataManager()
    
    private let appGroupID = "group.com.georgeliao.petalpulse"
    private let userDefaults: UserDefaults
    
    @Published var cachedAffirmations: [Affirmation] = []
    @Published var currentAffirmationIndex: Int = 0
    @Published var lastCacheUpdate: Date?
    
    private init() {
        self.userDefaults = UserDefaults(suiteName: appGroupID) ?? .standard
        loadCachedData()
    }
    
    var currentAffirmation: Affirmation? {
        guard !cachedAffirmations.isEmpty,
              currentAffirmationIndex < cachedAffirmations.count else {
            return nil
        }
        return cachedAffirmations[currentAffirmationIndex]
    }
    
    var shouldRefreshCache: Bool {
        guard let lastUpdate = lastCacheUpdate else { return true }
        
        let cacheAgeInHours = Date().timeIntervalSince(lastUpdate) / 3600
        return cacheAgeInHours >= 24 || cachedAffirmations.count < 5
    }
    
    var needsNewBatch: Bool {
        let remainingAffirmations = cachedAffirmations.count - currentAffirmationIndex
        return remainingAffirmations <= 5
    }
    
    func loadCachedData() {
        if let data = userDefaults.data(forKey: "cachedAffirmations"),
           let affirmations = try? JSONDecoder().decode([Affirmation].self, from: data) {
            cachedAffirmations = affirmations
        }
        
        currentAffirmationIndex = userDefaults.integer(forKey: "currentAffirmationIndex")
        lastCacheUpdate = userDefaults.object(forKey: "lastCacheUpdate") as? Date
    }
    
    func saveAffirmations(_ affirmations: [Affirmation]) {
        let combinedAffirmations = cachedAffirmations + affirmations
        
        let uniqueAffirmations = Array(Set(combinedAffirmations.map { $0.text }))
            .compactMap { text in
                combinedAffirmations.first { $0.text == text }
            }
            .prefix(50)
        
        cachedAffirmations = Array(uniqueAffirmations)
        
        if let data = try? JSONEncoder().encode(cachedAffirmations) {
            userDefaults.set(data, forKey: "cachedAffirmations")
        }
        
        lastCacheUpdate = Date()
        userDefaults.set(lastCacheUpdate, forKey: "lastCacheUpdate")
        
        WidgetCenter.shared.reloadAllTimelines()
    }
    
    func getNextAffirmation() -> Affirmation? {
        guard !cachedAffirmations.isEmpty else { return nil }
        
        if currentAffirmationIndex >= cachedAffirmations.count - 1 {
            currentAffirmationIndex = 0
        } else {
            currentAffirmationIndex += 1
        }
        
        userDefaults.set(currentAffirmationIndex, forKey: "currentAffirmationIndex")
        
        WidgetCenter.shared.reloadAllTimelines()
        
        return currentAffirmation
    }
    
    func getPreviousAffirmation() -> Affirmation? {
        guard !cachedAffirmations.isEmpty else { return nil }
        
        if currentAffirmationIndex <= 0 {
            currentAffirmationIndex = cachedAffirmations.count - 1
        } else {
            currentAffirmationIndex -= 1
        }
        
        userDefaults.set(currentAffirmationIndex, forKey: "currentAffirmationIndex")
        
        WidgetCenter.shared.reloadAllTimelines()
        
        return currentAffirmation
    }
    
    func rotateToNewAffirmation() {
        let calendar = Calendar.current
        let lastRotation = userDefaults.object(forKey: "lastDailyRotation") as? Date
        
        if let lastRotation = lastRotation,
           calendar.isDate(lastRotation, inSameDayAs: Date()) {
            return
        }
        
        _ = getNextAffirmation()
        userDefaults.set(Date(), forKey: "lastDailyRotation")
    }
    
    func generateAndCacheAffirmations() async {
        let preferences = UserPreferences.shared
        let openAI = OpenAIService.shared
        
        guard openAI.hasApiKey else { return }
        
        do {
            let affirmations = try await openAI.generateAffirmations(
                count: 30,
                theme: preferences.selectedTheme,
                toneSettings: preferences.toneSettings,
                userName: preferences.userName.isEmpty ? nil : preferences.userName,
                mood: preferences.shouldShowMoodCheckIn() ? nil : preferences.currentMood,
                timeOfDay: .current,
                isPoetic: false
            )
            
            await MainActor.run {
                saveAffirmations(affirmations)
            }
            
        } catch {
            print("Failed to generate affirmations: \(error)")
        }
    }
    
    func generatePoeticAffirmation() async -> Affirmation? {
        let preferences = UserPreferences.shared
        let openAI = OpenAIService.shared
        
        guard openAI.hasApiKey, preferences.isPoeticModeEnabled else { return nil }
        
        do {
            let affirmations = try await openAI.generateAffirmations(
                count: 1,
                theme: preferences.selectedTheme,
                toneSettings: preferences.toneSettings,
                userName: preferences.userName.isEmpty ? nil : preferences.userName,
                mood: preferences.shouldShowMoodCheckIn() ? nil : preferences.currentMood,
                timeOfDay: .current,
                isPoetic: true
            )
            
            return affirmations.first
            
        } catch {
            print("Failed to generate poetic affirmation: \(error)")
            return nil
        }
    }
    
    func clearCache() {
        cachedAffirmations.removeAll()
        currentAffirmationIndex = 0
        lastCacheUpdate = nil
        
        userDefaults.removeObject(forKey: "cachedAffirmations")
        userDefaults.removeObject(forKey: "currentAffirmationIndex")
        userDefaults.removeObject(forKey: "lastCacheUpdate")
        userDefaults.removeObject(forKey: "lastDailyRotation")
        
        WidgetCenter.shared.reloadAllTimelines()
    }
    
    var debugInfo: String {
        """
        Cached Affirmations: \(cachedAffirmations.count)
        Current Index: \(currentAffirmationIndex)
        Last Update: \(lastCacheUpdate?.formatted() ?? "Never")
        Should Refresh: \(shouldRefreshCache)
        Needs New Batch: \(needsNewBatch)
        """
    }
}

extension SharedDataManager {
    func scheduleBackgroundRefresh() {
        guard shouldRefreshCache || needsNewBatch else { return }
        
        Task {
            await generateAndCacheAffirmations()
        }
    }
}