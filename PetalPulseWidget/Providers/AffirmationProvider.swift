import WidgetKit
import SwiftUI

struct AffirmationProvider: TimelineProvider {
    func placeholder(in context: Context) -> AffirmationEntry {
        AffirmationEntry(
            date: Date(),
            affirmation: Affirmation(
                text: "You are exactly where you need to be in this moment.",
                theme: .gratitude
            )
        )
    }
    
    func getSnapshot(in context: Context, completion: @escaping (AffirmationEntry) -> ()) {
        let entry = AffirmationEntry(
            date: Date(),
            affirmation: getCurrentAffirmation() ?? createFallbackAffirmation()
        )
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        let currentDate = Date()
        let affirmation = getCurrentAffirmation() ?? createFallbackAffirmation()
        
        let entry = AffirmationEntry(date: currentDate, affirmation: affirmation)
        
        let nextUpdateDate = Calendar.current.date(
            byAdding: .hour,
            value: 1,
            to: currentDate
        ) ?? currentDate.addingTimeInterval(3600)
        
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdateDate))
        completion(timeline)
    }
    
    private func getCurrentAffirmation() -> Affirmation? {
        let sharedDefaults = UserDefaults(suiteName: "group.com.georgeliao.petalpulse")
        
        guard let data = sharedDefaults?.data(forKey: "cachedAffirmations"),
              let affirmations = try? JSONDecoder().decode([Affirmation].self, from: data),
              !affirmations.isEmpty else {
            return nil
        }
        
        let currentIndex = sharedDefaults?.integer(forKey: "currentAffirmationIndex") ?? 0
        let safeIndex = min(currentIndex, affirmations.count - 1)
        
        return affirmations[safeIndex]
    }
    
    private func createFallbackAffirmation() -> Affirmation {
        let fallbackTexts = [
            "Today brings new opportunities for growth and joy.",
            "You have the strength to overcome any challenge.",
            "Your unique gifts make the world a better place.",
            "Every step forward is progress worth celebrating.",
            "You are worthy of love, success, and happiness."
        ]
        
        let timeOfDay = TimeOfDay.current
        let themes: [AffirmationTheme] = [.gratitude, .confidence, .peace, .hope, .strength]
        
        let randomText = fallbackTexts.randomElement() ?? fallbackTexts[0]
        let randomTheme = themes.randomElement() ?? .gratitude
        
        return Affirmation(
            text: randomText,
            theme: randomTheme,
            timeOfDay: timeOfDay
        )
    }
}

struct AffirmationEntry: TimelineEntry {
    let date: Date
    let affirmation: Affirmation
}