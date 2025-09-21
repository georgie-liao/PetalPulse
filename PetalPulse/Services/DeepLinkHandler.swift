import Foundation
import SwiftUI

@Observable
class DeepLinkHandler {
    static let shared = DeepLinkHandler()
    
    var currentTab: AppTab = .home
    var showingSettings = false
    var showingMoodSelector = false
    var shouldRefreshAffirmation = false
    
    private init() {}
    
    func handleURL(_ url: URL) {
        guard url.scheme == "petalpulse" else { return }
        
        switch url.host {
        case "home":
            currentTab = .home
            
        case "settings":
            currentTab = .home
            showingSettings = true
            
        case "mood":
            currentTab = .home
            showingMoodSelector = true
            
        case "refresh":
            currentTab = .home
            shouldRefreshAffirmation = true
            
        case "theme":
            if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
               let queryItems = components.queryItems,
               let themeString = queryItems.first(where: { $0.name == "type" })?.value,
               let theme = AffirmationTheme(rawValue: themeString) {
                UserPreferences.shared.selectedTheme = theme
                currentTab = .home
                shouldRefreshAffirmation = true
            }
            
        default:
            currentTab = .home
        }
    }
    
    func resetFlags() {
        shouldRefreshAffirmation = false
    }
    
    static func createShareURL(for affirmation: Affirmation) -> URL? {
        var components = URLComponents()
        components.scheme = "petalpulse"
        components.host = "share"
        components.queryItems = [
            URLQueryItem(name: "theme", value: affirmation.theme.rawValue),
            URLQueryItem(name: "text", value: affirmation.text)
        ]
        return components.url
    }
    
    static func createWidgetURL() -> URL? {
        var components = URLComponents()
        components.scheme = "petalpulse"
        components.host = "home"
        return components.url
    }
}

enum AppTab: String, CaseIterable {
    case home = "home"
    
    var title: String {
        switch self {
        case .home: return "Home"
        }
    }
    
    var icon: String {
        switch self {
        case .home: return "leaf.fill"
        }
    }
}