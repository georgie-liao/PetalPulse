import Foundation

@Observable
class UserPreferences {
    static let shared = UserPreferences()
    
    private let userDefaults = UserDefaults(suiteName: "group.com.georgeliao.petalpulse") ?? .standard
    
    var userName: String {
        get { userDefaults.string(forKey: "userName") ?? "" }
        set { userDefaults.set(newValue, forKey: "userName") }
    }
    
    var selectedTheme: AffirmationTheme {
        get {
            if let themeString = userDefaults.string(forKey: "selectedTheme"),
               let theme = AffirmationTheme(rawValue: themeString) {
                return theme
            }
            return .gratitude
        }
        set { userDefaults.set(newValue.rawValue, forKey: "selectedTheme") }
    }
    
    var toneSettings: ToneSettings {
        get {
            if let data = userDefaults.data(forKey: "toneSettings"),
               let settings = try? JSONDecoder().decode(ToneSettings.self, from: data) {
                return settings
            }
            return ToneSettings()
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                userDefaults.set(data, forKey: "toneSettings")
            }
        }
    }
    
    var isPoeticModeEnabled: Bool {
        get { userDefaults.bool(forKey: "isPoeticModeEnabled") }
        set { userDefaults.set(newValue, forKey: "isPoeticModeEnabled") }
    }
    
    var lastMoodCheckIn: Date? {
        get { userDefaults.object(forKey: "lastMoodCheckIn") as? Date }
        set { userDefaults.set(newValue, forKey: "lastMoodCheckIn") }
    }
    
    var currentMood: Int {
        get { userDefaults.integer(forKey: "currentMood") }
        set { userDefaults.set(newValue, forKey: "currentMood") }
    }
    
    var dailyMoodHistory: [MoodEntry] {
        get {
            if let data = userDefaults.data(forKey: "dailyMoodHistory"),
               let history = try? JSONDecoder().decode([MoodEntry].self, from: data) {
                return history
            }
            return []
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                userDefaults.set(data, forKey: "dailyMoodHistory")
            }
        }
    }
    
    var hasCompletedOnboarding: Bool {
        get { userDefaults.bool(forKey: "hasCompletedOnboarding") }
        set { userDefaults.set(newValue, forKey: "hasCompletedOnboarding") }
    }
    
    var lastAffirmationRefresh: Date? {
        get { userDefaults.object(forKey: "lastAffirmationRefresh") as? Date }
        set { userDefaults.set(newValue, forKey: "lastAffirmationRefresh") }
    }
    
    private init() {}
    
    func addMoodEntry(_ mood: Int) {
        let entry = MoodEntry(mood: mood, date: Date())
        var history = dailyMoodHistory
        
        if let existingIndex = history.firstIndex(where: { Calendar.current.isDate($0.date, inSameDayAs: Date()) }) {
            history[existingIndex] = entry
        } else {
            history.append(entry)
        }
        
        let oneWeekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        history = history.filter { $0.date >= oneWeekAgo }
        
        dailyMoodHistory = history
        currentMood = mood
        lastMoodCheckIn = Date()
    }
    
    func shouldShowMoodCheckIn() -> Bool {
        guard let lastCheckIn = lastMoodCheckIn else { return true }
        return !Calendar.current.isDate(lastCheckIn, inSameDayAs: Date())
    }
    
    func getRecentMoodTrend() -> String {
        let recentMoods = dailyMoodHistory.suffix(3).map { $0.mood }
        guard recentMoods.count >= 2 else { return "neutral" }
        
        let average = Double(recentMoods.reduce(0, +)) / Double(recentMoods.count)
        
        if average >= 1 { return "positive" }
        else if average <= -1 { return "challenging" }
        else { return "neutral" }
    }
}

struct MoodEntry: Codable, Identifiable {
    let id: UUID
    let mood: Int
    let date: Date
    
    init(mood: Int, date: Date) {
        self.id = UUID()
        self.mood = mood
        self.date = date
    }
    
    var emoji: String {
        switch mood {
        case -2: return "😫"
        case -1: return "😔"
        case 0: return "😐"
        case 1: return "😊"
        case 2: return "😄"
        default: return "😐"
        }
    }
    
    var description: String {
        switch mood {
        case -2: return "Very Difficult"
        case -1: return "Challenging"
        case 0: return "Neutral"
        case 1: return "Good"
        case 2: return "Excellent"
        default: return "Neutral"
        }
    }
}